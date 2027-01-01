local function load(...)
	local ns = {}
	for _, file in ipairs({ ... }) do assert(loadfile("Wuber2/Core/" .. file .. ".lua"))("Wuber2", ns) end
	return ns
end
local Ranking, Ratings = load("Ranking").Ranking, load("Ratings").Ratings

local function order(drivers)
	local keys = {}
	for _, d in ipairs(Ranking.Sort(drivers)) do keys[#keys + 1] = d.key end
	return table.concat(keys, " ")
end

test("the best rated driver stands first, whoever has been on duty longer", function()
	equal(order({ { key = "a", rating = 480, start = 1 }, { key = "b", rating = 481, start = 900 } }), "b a")
end)

test("same rating: longer on duty stands higher", function()
	equal(order({ { key = "a", rating = 450, start = 300 }, { key = "b", rating = 450, start = 100 },
		{ key = "c", rating = 450, start = 200 } }), "b c a")
end)

test("drivers without votes come last but are listed, longest on duty first", function()
	equal(order({ { key = "new", start = 50 }, { key = "newer", start = 60 }, { key = "bad", rating = 100, start = 99 } }),
		"bad new newer")
end)

test("the order does not depend on the order of arrival", function()
	local drivers = {}
	for i = 1, 60 do
		drivers[i] = { key = ("d%02d"):format(i), rating = i % 7 > 0 and 300 + i % 5 * 50 or nil, start = i % 4 }
	end
	local want = order(drivers)
	for _ = 1, 20 do
		for i = #drivers, 2, -1 do
			local j = math.random(i)
			drivers[i], drivers[j] = drivers[j], drivers[i]
		end
		equal(order(drivers), want)
	end
	equal(#Ranking.Sort(drivers), 60, "nobody is left out")
end)

test("the ranking reads rating, start and key, and nothing else", function()
	local allowed = { rating = true, start = true, key = true }
	local function guarded(fields)
		return setmetatable({}, { __index = function(_, k)
			assert(allowed[k], "the ranking looked at ." .. tostring(k))
			return fields[k]
		end })
	end
	for _, ra in ipairs({ 0, 400, 500 }) do
		for _, rb in ipairs({ 0, 400, 500 }) do
			for s = 1, 3 do
				Ranking.Above(guarded({ key = "a", rating = ra > 0 and ra or nil, start = 2 }),
					guarded({ key = "b", rating = rb > 0 and rb or nil, start = s }))
			end
		end
	end
end)

test("the rating is the plain average, in hundredths", function()
	local store = Ratings.New({})
	for i, stars in ipairs({ 5, 5, 4 }) do Ratings.Set(store, "driver", "rider" .. i, stars) end
	local rating, votes = Ratings.Of(store, "driver")
	equal(rating, 467)
	equal(votes, 3)
	equal((Ratings.Of(store, "nobody")), nil)
end)

test("one vote per rider and driver: a new one replaces the old one", function()
	local store = Ratings.New({})
	Ratings.Set(store, "driver", "rider", 5)
	Ratings.Set(store, "driver", "rider", 5)
	Ratings.Set(store, "driver", "rider", 2)
	local rating, votes = Ratings.Of(store, "driver")
	equal(rating, 200)
	equal(votes, 1)
end)

test("no vote for oneself and no impossible stars", function()
	local store = Ratings.New({})
	equal(Ratings.Set(store, "me", "me", 5), false)
	for _, stars in ipairs({ 0, 6, 4.5, -1, "5" }) do equal(Ratings.Set(store, "driver", "rider", stars), false) end
	equal(select(2, Ratings.Of(store, "driver")), 0)
end)

test("a flood of invented drivers stops at the limit, old votes can still change", function()
	local store = Ratings.New({})
	for i = 1, Ratings.MAX_PER_RIDER + 50 do Ratings.Set(store, "d" .. i, "flooder", 1) end
	equal(store.perRider.flooder, Ratings.MAX_PER_RIDER)
	equal(Ratings.Set(store, "d1", "flooder", 3), true)
	equal(Ratings.New(store.votes).perRider.flooder, Ratings.MAX_PER_RIDER, "counted again after a login")
end)
