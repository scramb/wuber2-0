-- Every text on the screen has a German translation with the same placeholders.
local Game = require("game")

test("German is complete", function()
	local function locale(code)
		local ns, env = {}, setmetatable({ GetLocale = function() return code end }, { __index = _G })
		setfenv(assert(loadfile("Wuber2/Core/Locale.lua")), env)
		local chunk = assert(loadfile("Wuber2/Core/Locale.lua"))
		setfenv(chunk, env)("Wuber2", ns)
		return ns.L
	end
	local de = locale("deDE")
	local function check(key)
		local text = rawget(de, key)
		assert(text, "no German for: " .. key)
		local function marks(s) local m = {} for x in s:gmatch("%%[sd]") do m[#m + 1] = x end return table.concat(m) end
		equal(marks(text), marks(key), key)
	end
	for _, file in ipairs(Game.files) do
		local f = assert(io.open(file, "rb"))
		local source = f:read("*a")
		f:close()
		if not file:find("Locale") then
			for key in source:gmatch('L%["(.-)"%]') do check(key) end
			for block in source:gmatch("local STATES = (%b{})") do for key in block:gmatch('= "(.-)"') do check(key) end end
			for block in source:gmatch("local REFUSED = (%b{})") do for key in block:gmatch('= "(.-)"') do check(key) end end
			for key in source:gmatch('{ %d+, "(.-)" }') do check(key) end
		end
	end
end)
