-- The driver's side: going on duty, the queue, invites, the next rider to summon, earnings.
local _, ns = ...
local Driver = { queue = {} } -- queue: { key, name, address, id, state, at }, first come first served
ns.Driver = Driver
local Network, Protocol = ns.Network, ns.Protocol

local ANNOUNCE_EVERY = 60
local CHANGE_GAP = 10     -- s between two announcements when queue or price change quickly
local HELLO_GAP = 15      -- s: newcomers get an extra announcement, at most this often
local JOIN_WAIT = 90      -- s an invited rider has to join
local MAX_QUEUE = 20
local lastAnnounced = 0
local helloWaiting = false
local recent = {}         -- [key] = true: riders of this shift, for the ledger

function Driver.CanDrive()
	local _, class = UnitClass("player")
	return class == "WARLOCK" and (IsPlayerSpell or IsSpellKnown)(ns.RITUAL_OF_SUMMONING) == true
end

function Driver.OnDuty() return ns.char.duty ~= nil end

function Driver.Announce()
	local duty = ns.char.duty
	if not duty then return end
	lastAnnounced = ns.Now()
	Network.Broadcast(Protocol.Duty({ paused = duty.paused, start = duty.start, price = ns.char.price,
		mapID = ns.Plain(C_Map.GetBestMapForUnit("player")), queue = #Driver.queue,
		place = ns.Plain(GetSubZoneText()) or "" }), "duty")
end

local announceWaiting = false
local function changed()
	ns.char.queue = Driver.queue
	local gap = CHANGE_GAP - (ns.Now() - lastAnnounced)
	if gap <= 0 then
		Driver.Announce()
	elseif not announceWaiting then
		announceWaiting = true
		ns.After(gap, function()
			announceWaiting = false
			Driver.Announce()
		end)
	end
	ns.Fire("DRIVE")
end

---------------------------------------------------------------------------
-- The shift
---------------------------------------------------------------------------

function Driver.Start()
	if Driver.OnDuty() then return end
	if not Driver.CanDrive() then return ns.Print(ns.L["Only a Warlock who knows Ritual of Summoning can drive."]) end
	ns.char.duty = { start = ns.Now() }
	recent = {}
	changed()
end

function Driver.Stop()
	if not Driver.OnDuty() then return end
	for _, rider in ipairs(Driver.queue) do Network.Whisper(rider.address, "N", rider.id, "off") end
	Driver.queue, ns.char.queue, ns.char.duty = {}, nil, nil
	Network.Broadcast("X", "duty") -- (takes the place of an announcement that still waits)
	ns.Fire("DRIVE")
end

-- A break keeps the place in the list: the driver stays visible and is marked as paused.
function Driver.TogglePause()
	if not Driver.OnDuty() then return end
	ns.char.duty.paused = not ns.char.duty.paused or nil
	changed()
end

function Driver.SetPrice(copper)
	ns.char.price = copper
	changed()
end

---------------------------------------------------------------------------
-- The queue
---------------------------------------------------------------------------

local function find(key)
	for i, rider in ipairs(Driver.queue) do
		if rider.key == key then return rider, i end
	end
end

local function tellPositions()
	for i, rider in ipairs(Driver.queue) do
		if rider.state == "waiting" and rider.told ~= i then
			rider.told = i
			Network.Whisper(rider.address, "A", rider.id, i)
		end
	end
end

local function remove(key)
	local _, i = find(key)
	if not i then return end
	table.remove(Driver.queue, i)
	tellPositions()
	changed()
end

Network.On("Q", "WHISPER", function(fields, sender, key)
	local id, price = fields[2], Protocol.Whole(fields[3], 0, Protocol.MAX_PRICE)
	if not id or not id:match("^%d+$") or #id > 9 or not price then return end
	local duty, rider = ns.char.duty, find(key)
	local no = not duty and "off" or duty.paused and "paused" or price ~= ns.char.price and "price"
		or not rider and #Driver.queue >= MAX_QUEUE and "full"
	if no then return Network.Whisper(sender, "N", id, no) end
	if rider then
		rider.id, rider.address, rider.told = id, sender, nil -- (asked again, say after a /reload: same place)
		if rider.state ~= "waiting" then rider.state, rider.at = "waiting", ns.Now() end
	else
		Driver.queue[#Driver.queue + 1] = { key = key, name = ns.DisplayName(sender), address = sender, id = id,
			state = "waiting", at = ns.Now() }
		ns.Print(ns.L["%s wants a summon."]:format(ns.DisplayName(sender)))
	end
	recent[key] = true
	tellPositions()
	changed()
end)

Network.On("C", "WHISPER", function(fields, _, key)
	local rider = find(key)
	if rider and rider.id == fields[2] then remove(key) end
end)

Network.On("L", "WHISPER", function(fields, _, key)
	local rider = find(key)
	if rider and rider.id == fields[2] then remove(key) end
end)

function Driver.Remove(key)
	local rider = find(key)
	if not rider then return end
	Network.Whisper(rider.address, "N", rider.id, "removed")
	remove(key)
end

---------------------------------------------------------------------------
-- Invites: riders in the order they asked, as long as the group has room
---------------------------------------------------------------------------

local function room()
	if IsInGroup() and not UnitIsGroupLeader("player") then return 0 end
	local used = math.max(1, GetNumGroupMembers())
	for _, rider in ipairs(Driver.queue) do
		if rider.state == "invited" then used = used + 1 end
	end
	return (IsInRaid() and 40 or 5) - used
end

local function tick()
	if not Driver.OnDuty() then return end
	local now, dirty, late = ns.Now(), false, nil
	local free = room()
	for _, rider in ipairs(Driver.queue) do
		if rider.state ~= "grouped" and ns.GroupUnit(rider.key) then
			rider.state, dirty = "grouped", true
		elseif rider.state == "grouped" and not ns.GroupUnit(rider.key) then
			rider.state, rider.at, dirty = "waiting", now, true -- (left the group without a summon)
		elseif rider.state == "invited" and now - rider.at > JOIN_WAIT then
			late = rider
		elseif rider.state == "waiting" and free > 0 and not InCombatLockdown() then
			free = free - 1
			rider.state, rider.at, dirty = "invited", now, true
			C_PartyInfo.InviteUnit(rider.address)
			Network.Whisper(rider.address, "S", rider.id, "invited")
		end
	end
	if late then
		Network.Whisper(late.address, "N", late.id, "timeout")
		remove(late.key)
	elseif dirty then
		ns.Fire("DRIVE")
	end
	if now - lastAnnounced >= ANNOUNCE_EVERY then Driver.Announce() end
end

-- The rider whose summon is next, and their unit token.
function Driver.Next()
	for _, rider in ipairs(Driver.queue) do
		local unit = rider.state == "grouped" and ns.GroupUnit(rider.key)
		if unit then return rider, unit end
	end
end

function Driver.Summoning(rider)
	Network.Whisper(rider.address, "S", rider.id, "summoning")
end

---------------------------------------------------------------------------
-- Earnings: gold that riders of this shift put into a finished trade
---------------------------------------------------------------------------

local partner, offered = nil, 0
ns.On("TRADE_SHOW", function() partner, offered = ns.Key(ns.UnitDisplayName("NPC")), 0 end)
local function lookAtGold() offered = tonumber(ns.Plain(GetTargetTradeMoney())) or 0 end
ns.On("TRADE_MONEY_CHANGED", lookAtGold)
ns.On("TRADE_ACCEPT_UPDATE", lookAtGold)
ns.On("UI_INFO_MESSAGE", function(_, text)
	if ns.Plain(text) ~= ERR_TRADE_COMPLETE or not partner then return end
	if recent[partner] and offered > 0 then
		ns.char.earned = ns.char.earned + offered
		ns.Fire("DRIVE")
	end
	partner, offered = nil, 0
end)

---------------------------------------------------------------------------

-- Somebody new is listening: say again that I am here, each driver at their own moment.
Network.On("H", "CHANNEL", function()
	if not Driver.OnDuty() or helloWaiting then return end
	helloWaiting = true
	ns.After(math.max(0, HELLO_GAP - (ns.Now() - lastAnnounced)) + math.random(1, 10), function()
		helloWaiting = false
		Driver.Announce()
	end)
end)

-- A /reload keeps the shift. A new login ends it: nobody collects duty time while logged out.
ns.On("PLAYER_ENTERING_WORLD", function(isLogin)
	if isLogin then
		Driver.queue, ns.char.queue, ns.char.duty = {}, nil, nil
		ns.Fire("DRIVE")
	end
end)

ns.Listen("CONNECTED", function() Driver.Announce() end)
for _, event in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA" }) do
	ns.On(event, function()
		if Driver.OnDuty() and ns.Now() - lastAnnounced >= HELLO_GAP then Driver.Announce() end
	end)
end

ns.Listen("READY", function()
	Driver.queue = ns.char.queue or {}
	for _, rider in ipairs(Driver.queue) do recent[rider.key] = true end
	ns.Every(2, tick)
end)
ns.On("GROUP_ROSTER_UPDATE", function() if ns.char then tick() end end)
