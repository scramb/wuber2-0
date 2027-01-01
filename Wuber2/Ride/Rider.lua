-- The rider's side of a ride: request -> accepted -> invited -> summoned -> arrived -> rate.
local _, ns = ...
local Rider = {}
ns.Rider = Rider
local Network, Board, Protocol = ns.Network, ns.Board, ns.Protocol

local ANSWER_WAIT = 30  -- s for the driver's client to answer
local MAX_TRIPS = 200

Rider.ride = nil        -- { id, key, name, address, price, place, state, position }

local function set(state)
	Rider.ride.state = state
	ns.Fire("RIDE")
end

local function finish(text)
	Rider.ride, ns.char.ride = nil, nil
	if text then ns.Print(text) end
	ns.Fire("RIDE")
end

-- Every driver on the board can be asked, whatever their place in the list.
function Rider.Request(driver)
	if Rider.ride then return ns.Print(ns.L["You already have a ride. Cancel it first."]) end
	if driver.key == ns.MyKey() then return ns.Print(ns.L["You cannot ride with yourself."]) end
	local id = tostring(math.random(100000, 999999))
	Rider.ride = { id = id, key = driver.key, name = driver.name, address = driver.address, price = driver.price,
		place = Board.PlaceText(driver), state = "requested" }
	ns.char.ride = Rider.ride
	Network.Whisper(driver.address, "Q", id, driver.price)
	ns.Fire("RIDE")
	ns.After(ANSWER_WAIT, function()
		local r = Rider.ride
		if r and r.id == id and r.state == "requested" then
			Network.Whisper(r.address, "C", id)
			finish(ns.L["%s did not answer. Pick another driver."]:format(r.name))
		end
	end)
end

function Rider.Cancel()
	local r = Rider.ride
	if not r then return end
	Network.Whisper(r.address, "C", r.id)
	finish(ns.L["Ride cancelled."])
end

-- Only the driver I asked, about the ride I asked for.
local function mine(fields, key)
	local r = Rider.ride
	return r and r.key == key and r.id == fields[2] and r or nil
end

Network.On("A", "WHISPER", function(fields, _, key)
	local r = mine(fields, key)
	if not r or (r.state ~= "requested" and r.state ~= "accepted") then return end
	r.position = Protocol.Whole(fields[3], 1, 99)
	set("accepted")
end)

local REFUSED = {
	off = "%s is no longer on duty.", paused = "%s is taking a break.", full = "The queue of %s is full.",
	price = "%s has changed the price. Have another look.", removed = "%s has taken you off the queue.",
	timeout = "%s invited you, but you did not join.",
}
Network.On("N", "WHISPER", function(fields, _, key)
	local r = mine(fields, key)
	if r then finish(ns.L[REFUSED[fields[3]] or REFUSED.removed]:format(r.name)) end
end)

Network.On("S", "WHISPER", function(fields, _, key)
	local r = mine(fields, key)
	if not r then return end
	if fields[3] == "invited" and r.state == "accepted" then
		ns.Print(ns.L["%s has invited you. Accept the group invite."]:format(r.name))
		set("invited")
	elseif fields[3] == "summoning" and (r.state == "accepted" or r.state == "invited") then
		set("summoning")
	end
end)

-- The player clicked "Accept" in the game's own summon box. It counts for this ride only
-- while the driver is in my group (the cast itself may come from another Warlock of the crew).
local function summonAccepted()
	local r = Rider.ride
	if not r or r.state == "requested" or not ns.GroupUnit(r.key) then return end
	Network.Whisper(r.address, "L", r.id)
	table.insert(ns.char.trips, 1, { key = r.key, name = r.name, price = r.price, place = r.place, at = ns.Now() })
	ns.char.trips[MAX_TRIPS + 1] = nil
	if r.price > 0 then
		finish(ns.L["You have arrived. Pay %s %s and rate the ride."]:format(r.name, ns.FormatMoney(r.price)))
	else
		finish(ns.L["You have arrived. The ride with %s was free. Please rate it."]:format(r.name))
	end
	ns.Fire("ARRIVED", ns.char.trips[1])
end

ns.Listen("READY", function()
	hooksecurefunc(C_SummonInfo, "ConfirmSummon", summonAccepted)
	Rider.ride = ns.char.ride -- (kept over a /reload)
end)

ns.On("PLAYER_ENTERING_WORLD", function(isLogin)
	if Rider.ride and (isLogin or Rider.ride.state == "requested") then finish() end
end)

-- The driver went off duty or fell silent, and we are not in their group.
ns.Listen("BOARD", function()
	local r = Rider.ride
	if r and ns.Network.listening and ns.Now() - ns.Network.listening > 90 and not Board.drivers[r.key]
		and not ns.GroupUnit(r.key) then
		finish(ns.L["%s is no longer on duty."]:format(r.name))
	end
end)

-- Only a finished ride can be rated; a later ride or a second thought replaces the vote.
function Rider.Rate(trip, stars)
	for _, t in ipairs(ns.char.trips) do
		if t == trip then
			Board.Vote(trip.name, stars)
			ns.Fire("TRIPS")
			return
		end
	end
end
