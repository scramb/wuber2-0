-- A small stand-in for the game: several clients, each with the whole addon in its own
-- environment, on one chat channel. Only what the addon uses is here.
local Game = { time = 1000000, clients = {}, timers = {} }

local files = {}
for line in io.lines("Wuber2/Wuber2.toc") do
	local file = line:match("^([^#%s].-%.lua)%s*$")
	if file then files[#files + 1] = "Wuber2/" .. file:gsub("\\", "/") end
end
Game.files = files

-- A widget that takes every call. Scripts, text, attributes and visibility are remembered.
local function widget(client)
	local w = { scripts = {}, attributes = {}, shown = true, enabled = true }
	local methods = {
		SetScript = function(self, name, fn) self.scripts[name] = fn end,
		RegisterEvent = function(self, event)
			client.events[event] = client.events[event] or {}
			table.insert(client.events[event], self)
		end,
		SetText = function(self, text) self.text = tostring(text) end,
		GetText = function(self) return self.text or "" end,
		SetAttribute = function(self, k, v)
			assert(not client.combat, "a secure button changed in combat")
			self.attributes[k] = v
		end,
		Show = function(self) self.shown = true; if self.scripts.OnShow then self.scripts.OnShow(self) end end,
		Hide = function(self) self.shown = false end,
		SetShown = function(self, on) self.shown = on end,
		IsShown = function(self) return self.shown end,
		SetEnabled = function(self, on) self.enabled = on end,
		IsEnabled = function(self) return self.enabled end,
		GetStringHeight = function() return 20 end, GetWidth = function() return 140 end,
		CreateTexture = function() return widget(client) end,
		CreateFontString = function()
			local t = widget(client)
			client.texts[#client.texts + 1] = t
			return t
		end,
	}
	return setmetatable(w, { __index = function(_, k) return methods[k] or (k:match("^%u") and function() end) or nil end })
end

local function after(seconds, fn) table.insert(Game.timers, { at = Game.time + seconds, fn = fn }) end

function Game.Event(client, event, ...)
	for _, frame in ipairs(client.events[event] or {}) do frame.scripts.OnEvent(frame, event, ...) end
end

-- saved: the saved variables of an earlier session. options: class, faction, locale
function Game.Login(name, options, saved, isReload)
	options = options or {}
	local client = { name = name, events = {}, texts = {}, printed = {}, joined = false, sent = {}, group = {}, options = options }
	local env = setmetatable({}, { __index = _G })
	client.env = env
	env._G = env
	env.print = function(text) client.printed[#client.printed + 1] = text end
	env.CreateFrame = function(_, frameName)
		local w = widget(client)
		if frameName then env[frameName] = w end
		return w
	end
	env.UIParent, env.Minimap, env.GameTooltip = widget(client), widget(client), widget(client)
	env.UISpecialFrames, env.SlashCmdList = {}, {}
	env.GetServerTime = function() return Game.time end
	env.GetTime = function() return Game.time end
	env.date = os.date
	env.GetLocale = function() return options.locale or "enUS" end
	env.GetNormalizedRealmName = function() return "CAMWOWEU4Realm7PvE" end
	env.UnitFactionGroup = function() return options.faction or "Horde" end
	env.UnitClass = function() return "x", options.class or "WARRIOR" end
	env.IsPlayerSpell = function() return options.class == "WARLOCK" end
	local function memberName(unit)
		if unit == "player" then return name end
		if unit == "NPC" then return client.trading end
		local i = tonumber(unit:match("^party(%d)$"))
		return i and client.group[i]
	end
	env.UnitExists = function(unit) return memberName(unit) ~= nil end
	env.UnitName = function(unit)
		local full = memberName(unit)
		if full then return full:match("^(%S+) (.+)$") end
	end
	env.IsInGroup = function() return #client.group > 0 end
	env.IsInRaid = function() return false end
	env.UnitIsGroupLeader = function() return not client.notLeader end
	env.GetNumGroupMembers = function() return #client.group > 0 and #client.group + 1 or 0 end
	env.InCombatLockdown = function() return client.combat or false end
	env.GetSubZoneText = function() return "Valley of Strength" end
	env.C_Map = { GetBestMapForUnit = function() return 1454 end, GetMapInfo = function() return { name = "Orgrimmar" } end }
	env.C_Spell = { GetSpellName = function() return "Ritual of Summoning" end }
	env.C_PartyInfo = { InviteUnit = function(who) client.invited = who end }
	env.C_SummonInfo = { ConfirmSummon = function() end }
	env.hooksecurefunc = function(t, k, fn)
		local old = t[k]
		t[k] = function(...) old(...) fn(...) end
	end
	env.GetTargetTradeMoney = function() return client.tradeMoney or 0 end
	env.ERR_TRADE_COMPLETE = "Trade complete."
	env.GetChannelList = function() return 1, "General", false end
	env.JoinTemporaryChannel = function(channel) client.joined = channel end
	env.GetChannelName = function(channel) return client.joined == channel and 5 or 0 end
	env.C_Timer = {
		After = function(s, fn) after(s, function() if not client.gone then fn() end end) end,
		NewTicker = function(s, fn)
			local function again() if not client.gone then fn() after(s, again) end end
			after(s, again)
		end,
	}
	env.C_ChatInfo = {
		RegisterAddonMessagePrefix = function() end,
		SendAddonMessage = function(prefix, text, where, target)
			assert(#text <= 255, "message too long: " .. #text)
			if client.throttled then return 3 end
			client.sent[#client.sent + 1] = { text = text, where = where, target = target }
			Game.Deliver(client, text, where, target, prefix)
			return 0
		end,
	}
	for k, v in pairs(saved or {}) do env[k] = v end
	local ns = {}
	client.ns = ns
	for _, file in ipairs(files) do
		local chunk = assert(loadfile(file))
		setfenv(chunk, env)
		chunk("Wuber2", ns)
	end
	Game.clients[#Game.clients + 1] = client
	Game.Event(client, "PLAYER_LOGIN")
	Game.Event(client, "PLAYER_ENTERING_WORLD", not isReload, isReload or false)
	return client
end

function Game.Logout(client)
	client.gone = true
	for i, c in ipairs(Game.clients) do if c == client then table.remove(Game.clients, i) break end end
	return { Wuber2DB = client.env.Wuber2DB, Wuber2CharDB = client.env.Wuber2CharDB }
end

-- The server names the sender. Nobody can change that, and the tests do not either.
function Game.Deliver(from, text, where, target, prefix)
	for _, c in ipairs(Game.clients) do
		local hears
		if where == "CHANNEL" then hears = c.joined and c.joined == from.joined and not c.deaf else hears = c.name == target end
		if hears then Game.Event(c, "CHAT_MSG_ADDON", prefix or "Wuber2", text, where, from.name) end
	end
end

function Game.Run(seconds)
	local stop = Game.time + seconds
	while true do
		local first
		for i, t in ipairs(Game.timers) do
			if t.at <= stop and (not first or t.at < Game.timers[first].at) then first = i end
		end
		if not first then break end
		local t = table.remove(Game.timers, first)
		Game.time = math.max(Game.time, math.ceil(t.at))
		t.fn()
	end
	Game.time = stop
end

function Game.Group(...)
	local members = { ... }
	for _, c in ipairs(members) do
		c.group = {}
		for _, other in ipairs(members) do if other ~= c then table.insert(c.group, other.name) end end
		c.notLeader = c ~= members[1]
	end
	for _, c in ipairs(members) do Game.Event(c, "GROUP_ROSTER_UPDATE") end
end

function Game.Reset() Game.clients, Game.timers = {}, {} end

return Game
