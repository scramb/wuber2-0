-- The wire: one hidden chat channel per faction for what everybody may hear, addon whispers
-- for a booking. One outgoing queue, because the game allows about one message a second.
local _, ns = ...
local Network = { handlers = {} }
ns.Network = Network
local Protocol = ns.Protocol

local BURST, PER_SECOND = 5, 1
local HOLD = 2               -- s to wait after the game said "too fast"
local GAME_CHANNEL_WAIT = 60 -- s to let General and Trade take their usual numbers first
-- Enum.SendAddonMessageResult: throttled, channel throttled, locked during an encounter
local LATER = { [3] = true, [8] = true, [11] = true }

local queue = {}             -- { text, target or nil (the channel), slot }
local tokens, holdUntil = BURST, 0
local loginAt = 0

-- Since when I have been on the channel without a break (server time), nil while I am not.
Network.listening = nil

local function channelName()
	local faction = UnitFactionGroup("player")
	return faction == "Alliance" and "Wuber2A" or faction == "Horde" and "Wuber2H" or nil
end

local function channelIndex()
	local name = channelName()
	local index = name and ns.Plain((GetChannelName(name)))
	return type(index) == "number" and index > 0 and index or nil
end

---------------------------------------------------------------------------
-- Sending
---------------------------------------------------------------------------

-- slot: a waiting message of the same slot is replaced, so only the newest announcement goes out.
local function push(item, first)
	if item.slot then
		for i, waiting in ipairs(queue) do
			if waiting.slot == item.slot then queue[i] = item return end
		end
	end
	if first then
		local at = 1
		while queue[at] and queue[at].target do at = at + 1 end
		table.insert(queue, at, item)
	else
		queue[#queue + 1] = item
	end
end

function Network.Broadcast(text, slot) push({ text = text, slot = slot }) end

-- Bookings go ahead of announcements.
function Network.Whisper(target, ...) push({ text = table.concat({ ... }, ";"), target = target }, true) end

-- true: done with (sent, or refused for good). false: try again later.
local function transmit(item)
	local results
	if item.target then
		results = { pcall(C_ChatInfo.SendAddonMessage, Protocol.PREFIX, item.text, "WHISPER", item.target) }
	else
		local index = channelIndex()
		if not index then return true end -- (announcements repeat by themselves once I am back)
		results = { pcall(C_ChatInfo.SendAddonMessage, Protocol.PREFIX, item.text, "CHANNEL", index) }
	end
	local code = results[#results] -- older clients answer true/false, newer ones a code, some both
	if results[1] and LATER[code] then
		holdUntil = GetTime() + HOLD
		return false
	end
	return true
end

local function pump()
	tokens = math.min(BURST, tokens + PER_SECOND)
	while queue[1] and tokens >= 1 and GetTime() >= holdUntil do
		tokens = tokens - 1
		local item = table.remove(queue, 1)
		if not transmit(item) then
			table.insert(queue, 1, item)
			return
		end
	end
end

---------------------------------------------------------------------------
-- Receiving. Each letter has one handler: fn(fields, sender, key)
---------------------------------------------------------------------------

function Network.On(letter, where, fn)
	assert(not Network.handlers[letter], "two handlers for " .. letter)
	Network.handlers[letter] = { where = where, fn = fn }
end

ns.On("CHAT_MSG_ADDON", function(prefix, text, where, sender)
	prefix, text, where, sender = ns.Plain(prefix), ns.Plain(text), ns.Plain(where), ns.Plain(sender)
	if prefix ~= Protocol.PREFIX or not ns.world or type(text) ~= "string" then return end
	local key = ns.Key(sender)
	if not key then return end
	local fields = Protocol.Split(text)
	local handler = Network.handlers[fields[1]]
	-- A public word must come over the channel where everybody hears it, a booking by whisper.
	if handler and handler.where == where then handler.fn(fields, sender, key) end
end)

---------------------------------------------------------------------------
-- The channel
---------------------------------------------------------------------------

local function gameChannelsReady()
	return GetChannelList() ~= nil or GetTime() - loginAt > GAME_CHANNEL_WAIT
end

local function keepChannel()
	if channelIndex() then
		if not Network.listening then
			Network.listening = ns.Now()
			ns.Fire("CONNECTED")
		end
		return
	end
	if Network.listening then
		Network.listening = nil
		ns.Fire("DISCONNECTED")
	end
	local name = channelName()
	if name and gameChannelsReady() then JoinTemporaryChannel(name) end
end

ns.Listen("READY", function()
	loginAt = GetTime()
	C_ChatInfo.RegisterAddonMessagePrefix(Protocol.PREFIX)
	ns.Every(1, pump)
	ns.Every(5, keepChannel)
end)
