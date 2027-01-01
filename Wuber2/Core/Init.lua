-- Namespace, saved variables, event plumbing and small helpers.
local ADDON, ns = ...

ns.VERSION = "0.1.0"
ns.RITUAL_OF_SUMMONING = 698

-- The client can hand addons "secret" values during encounters. They must not be
-- compared or concatenated, so everything read from the game passes through here.
function ns.Plain(value)
	if issecretvalue and issecretvalue(value) then return nil end
	return value
end

---------------------------------------------------------------------------
-- Events: game events (ns.On) and the addon's own signals (ns.Listen / ns.Fire)
---------------------------------------------------------------------------

local frame = CreateFrame("Frame")
local gameHandlers, listeners = {}, {}

function ns.On(event, fn)
	if not gameHandlers[event] then
		gameHandlers[event] = {}
		frame:RegisterEvent(event)
	end
	table.insert(gameHandlers[event], fn)
end

frame:SetScript("OnEvent", function(_, event, ...)
	for _, fn in ipairs(gameHandlers[event]) do fn(...) end
end)

function ns.Listen(signal, fn)
	listeners[signal] = listeners[signal] or {}
	table.insert(listeners[signal], fn)
end

function ns.Fire(signal, ...)
	for _, fn in ipairs(listeners[signal] or {}) do fn(...) end
end

---------------------------------------------------------------------------
-- Time
---------------------------------------------------------------------------

-- Server time in seconds: the one clock every client shares.
function ns.Now() return GetServerTime() end

function ns.After(seconds, fn) C_Timer.After(seconds, fn) end

function ns.Every(seconds, fn) return C_Timer.NewTicker(seconds, fn) end

---------------------------------------------------------------------------
-- Names. WoW Forever characters are called "First Surname". The same player can arrive as
-- "First Surname", "First-Surname" or with a "-Realm" tail. Realm copies always carry
-- digits, parts of a name never do.
---------------------------------------------------------------------------

function ns.DisplayName(name)
	name = ns.Plain(name)
	if type(name) ~= "string" or name == "" then return nil end
	local person = name:match("^(%S+ %S+)%-.+$")
	if person then return person end
	local base, tail = name:match("^(.-)%-([^%-]+)$")
	if base and base ~= "" then
		local realm = ns.Plain(GetNormalizedRealmName and GetNormalizedRealmName())
		local squeezed = tail:gsub("[%s']", ""):lower()
		if tail:find("%d") or (realm and realm:gsub("[%s'%-]", ""):lower() == squeezed) then name = base end
	end
	if not name:find(" ", 1, true) then
		local first, last = name:match("^(.+)%-([^%-]+)$")
		if first then name = first .. " " .. last end
	end
	return name
end

-- One spelling per player, used as the key of every table.
function ns.Key(name)
	name = ns.DisplayName(name)
	return name and name:lower() or nil
end

-- On WoW Forever the second return of UnitName is the surname.
function ns.UnitDisplayName(unit)
	local first, second = UnitName(unit)
	first, second = ns.Plain(first), ns.Plain(second)
	if not first or first == "" or first == UNKNOWNOBJECT then return nil end
	if second and second ~= "" and not second:find("%d") and not first:find(" ", 1, true) then
		return first .. " " .. second
	end
	return ns.DisplayName(first)
end

function ns.MyKey() return ns.Key(ns.UnitDisplayName("player")) end

---------------------------------------------------------------------------
-- Group
---------------------------------------------------------------------------

-- The unit token of a group member, or nil.
function ns.GroupUnit(key)
	local prefix, count = "party", 4
	if IsInRaid() then prefix, count = "raid", 40 end
	for i = 1, count do
		local unit = prefix .. i
		if UnitExists(unit) and ns.Key(ns.UnitDisplayName(unit)) == key then return unit end
	end
end

---------------------------------------------------------------------------
-- Text
---------------------------------------------------------------------------

function ns.Print(text) print("|cff9d7bffWuber 2|r: " .. text) end

-- "1g 50s" / "75s" / "2" (gold) -> copper, or nil when it is no price.
function ns.ParseMoney(text)
	text = (text or ""):lower():gsub("%s", "")
	if text:match("^%d+$") then text = text .. "g" end
	local rest, total, units = text, 0, { g = 10000, s = 100, c = 1 }
	if rest == "" then return nil end
	while rest ~= "" do
		local amount, unit, tail = rest:match("^(%d+)([gsc])(.*)$")
		if not amount then return nil end
		total, rest = total + tonumber(amount) * units[unit], tail
	end
	return total <= ns.Protocol.MAX_PRICE and total or nil
end

function ns.FormatMoney(copper)
	if copper == 0 then return ns.L["free"] end
	local parts = {}
	local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
	if g > 0 then parts[#parts + 1] = "|cffffd700" .. g .. "g|r" end
	if s > 0 then parts[#parts + 1] = "|cffc7c7cf" .. s .. "s|r" end
	if c > 0 then parts[#parts + 1] = "|cffeda55f" .. c .. "c|r" end
	return table.concat(parts, " ")
end

function ns.FormatDuration(seconds)
	seconds = math.max(0, seconds)
	local h, m = math.floor(seconds / 3600), math.floor(seconds / 60) % 60
	if h > 0 then return ("%dh %02dm"):format(h, m) end
	return ("%dm %02ds"):format(m, seconds % 60)
end

---------------------------------------------------------------------------
-- Saved variables
---------------------------------------------------------------------------

-- Ratings of one faction on one ruleset never mix with another's: the same name can exist twice.
local function world()
	local realm = ns.Plain(GetNormalizedRealmName and GetNormalizedRealmName()) or ""
	return (UnitFactionGroup("player") or "Neutral") .. ":" .. (realm:match("%d(%a+)$") or "")
end

ns.On("PLAYER_LOGIN", function()
	Wuber2DB = Wuber2DB or {}
	Wuber2CharDB = Wuber2CharDB or {}
	ns.db, ns.char = Wuber2DB, Wuber2CharDB
	ns.db.worlds = ns.db.worlds or {}
	local w = world()
	ns.db.worlds[w] = ns.db.worlds[w] or { ratings = {}, names = {} }
	ns.world = ns.db.worlds[w]
	ns.char.votes = ns.char.votes or {}   -- [driver key] = the stars this character gave
	ns.char.trips = ns.char.trips or {}   -- finished rides, newest first
	ns.char.price = ns.char.price or 10000
	ns.char.earned = ns.char.earned or 0
	ns.Fire("READY")
end)
