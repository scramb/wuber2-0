-- The board: every driver I hear, and every rating I hear.
-- It only collects. The order is decided in Core/Ranking.lua and nowhere else.
local _, ns = ...
local Board = { drivers = {} } -- [key] = driver
ns.Board = Board
local Protocol, Ratings, Duty, Ranking, Network = ns.Protocol, ns.Ratings, ns.Duty, ns.Ranking, ns.Network

local STALE = 210            -- s without an announcement (one a minute) until a driver is taken off
local SHARE_EVERY = 300      -- s between two rounds of my own ratings
local known = {}             -- [key] = { start, ended }: what Duty.Accept checks a claim against
local changed = false        -- the screen is redrawn at most once a second

function Board.Changed() changed = true end

function Board.List() return Ranking.Sort(Board.drivers) end

local function refreshRating(driver)
	driver.rating, driver.votes = Ratings.Of(Board.ratings, driver.key)
end

---------------------------------------------------------------------------
-- Drivers
---------------------------------------------------------------------------

Network.On("D", "CHANNEL", function(fields, sender, key)
	local said = Protocol.ReadDuty(fields)
	if not said or not Network.listening then return end
	local now = ns.Now()
	local start = Duty.Accept(known[key], said.start, now, Network.listening)
	known[key] = { start = start }
	local driver = Board.drivers[key] or { key = key }
	driver.name, driver.address = ns.DisplayName(sender), sender
	driver.start, driver.heard = start, now
	driver.price, driver.paused, driver.queue = said.price, said.paused, said.queue
	driver.mapID, driver.place = said.mapID, said.place
	refreshRating(driver)
	Board.drivers[key] = driver
	Board.Changed()
end)

Network.On("X", "CHANNEL", function(_, _, key)
	if not Board.drivers[key] and not known[key] then return end
	known[key] = { start = ns.Now(), ended = ns.Now() }
	Board.drivers[key] = nil
	Board.Changed()
end)

local function dropSilent()
	local now = ns.Now()
	for key, driver in pairs(Board.drivers) do
		if now - driver.heard > STALE then
			Board.drivers[key] = nil -- (known[key] stays: back on air, they keep their place)
			Board.Changed()
		end
	end
end

function Board.PlaceText(driver)
	local info = driver.mapID > 0 and C_Map.GetMapInfo(driver.mapID)
	local zone = info and info.name or nil
	if driver.place ~= "" and zone and driver.place ~= zone then return driver.place .. ", " .. zone end
	return zone or (driver.place ~= "" and driver.place) or "?"
end

---------------------------------------------------------------------------
-- Ratings
---------------------------------------------------------------------------

local function store(driverKey, driverName, riderKey, riderName, stars)
	if not Ratings.Set(Board.ratings, driverKey, riderKey, stars) then return end
	ns.world.names[driverKey], ns.world.names[riderKey] = driverName, riderName
	if Board.drivers[driverKey] then refreshRating(Board.drivers[driverKey]) end
	Board.Changed()
end

-- The rider is the sender, as named by the game server. Never somebody named in the text.
Network.On("R", "CHANNEL", function(fields, sender, key)
	for _, vote in ipairs(Protocol.ReadRatings(fields)) do
		local driverKey = ns.Key(vote[1])
		if driverKey then store(driverKey, ns.DisplayName(vote[1]), key, ns.DisplayName(sender), vote[2]) end
	end
end)

function Board.NameOf(key) return ns.world.names[key] or key end

-- My own vote after a ride. Good and bad ones go out the same way.
function Board.Vote(driverName, stars)
	local driverKey, me = ns.Key(driverName), ns.UnitDisplayName("player")
	if not driverKey or not me or driverKey == ns.Key(me) then return end
	ns.char.votes[driverKey] = stars
	store(driverKey, driverName, ns.Key(me), me, stars)
	for _, text in ipairs(Protocol.Ratings({ { driverName, stars } })) do Network.Broadcast(text) end
end

-- Repeat my votes for the drivers on the board, so that riders who came later hear them too.
function Board.ShareVotes()
	local votes = {}
	for _, driver in ipairs(Board.List()) do
		local stars = ns.char.votes[driver.key]
		if stars then votes[#votes + 1] = { driver.name, stars } end
	end
	for i, text in ipairs(Protocol.Ratings(votes)) do Network.Broadcast(text, "ratings" .. i) end
end

local function shareLater()
	ns.After(SHARE_EVERY + math.random(0, 60), function()
		Board.ShareVotes()
		shareLater()
	end)
end

---------------------------------------------------------------------------

ns.Listen("READY", function()
	Board.ratings = Ratings.New(ns.world.ratings)
	ns.Every(1, function()
		dropSilent()
		if changed then
			changed = false
			ns.Fire("BOARD")
		end
	end)
	shareLater()
end)

-- New on the channel: ask who is on duty instead of waiting a minute for it.
ns.Listen("CONNECTED", function()
	Network.Broadcast("H")
	ns.After(30, Board.ShareVotes)
end)
