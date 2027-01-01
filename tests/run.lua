-- lua5.1 tests/run.lua   (from the root of the repository)
package.path = "tests/?.lua;" .. package.path
math.randomseed(7)
local passed, failed = 0, 0

function test(name, fn)
	require("game").Reset()
	local ok, err = xpcall(fn, debug.traceback)
	if ok then passed = passed + 1 else
		failed = failed + 1
		print("FAIL  " .. name .. "\n" .. err)
	end
end

function equal(got, want, what)
	if got ~= want then error((what or "value") .. ": got " .. tostring(got) .. ", want " .. tostring(want), 2) end
end

for _, name in ipairs({ "ranking_test", "duty_test", "protocol_test", "locale_test", "ride_test" }) do require(name) end
print(passed .. " passed, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
