-- Who gave whom how many stars, and the average that follows from it.
--
-- RULES (docs/RANKING.md explains each one):
--  * One rider, one vote per driver. A new vote replaces the old one.
--  * A vote counts only when the rider sent it. The game server names the sender of every
--    message, so nobody can vote in another player's name, and votes are never passed on.
--  * Nobody can rate themselves.
--  * The rating is the plain average of all votes. No weights, no bonus, no decay.
--
-- This file is pure: it works on the table it is given.
local _, ns = ...
local Ratings = {}
ns.Ratings = Ratings

-- One sender can rate at most this many drivers on my client. Far more than anybody rides with;
-- it only keeps a flood of invented names out of the saved file.
Ratings.MAX_PER_RIDER = 500

-- The store is { [driver key] = { [rider key] = stars } }.
function Ratings.New(votes)
	local perRider = {}
	for _, riders in pairs(votes) do
		for rider in pairs(riders) do perRider[rider] = (perRider[rider] or 0) + 1 end
	end
	return { votes = votes, perRider = perRider }
end

-- Returns true when the vote changed something.
function Ratings.Set(store, driver, rider, stars)
	if not driver or not rider or driver == rider then return false end
	if type(stars) ~= "number" or stars < 1 or stars > 5 or stars % 1 ~= 0 then return false end
	local riders = store.votes[driver]
	local old = riders and riders[rider]
	if old == stars then return false end
	if not old then
		local given = store.perRider[rider] or 0
		if given >= Ratings.MAX_PER_RIDER then return false end
		store.perRider[rider] = given + 1
	end
	if not riders then
		riders = {}
		store.votes[driver] = riders
	end
	riders[rider] = stars
	return true
end

-- The rating in hundredths of a star (483 = 4.83) and the number of votes; nil, 0 without votes.
-- Whole hundredths on purpose: the list compares exactly the number it shows.
function Ratings.Of(store, driver)
	local sum, count = 0, 0
	for _, stars in pairs(store.votes[driver] or {}) do sum, count = sum + stars, count + 1 end
	if count == 0 then return nil, 0 end
	return math.floor(sum * 100 / count + 0.5), count
end

-- Every single vote behind a rating, best first, for the detail view.
function Ratings.List(store, driver)
	local list = {}
	for rider, stars in pairs(store.votes[driver] or {}) do list[#list + 1] = { rider = rider, stars = stars } end
	table.sort(list, function(a, b)
		if a.stars ~= b.stars then return a.stars > b.stars end
		return a.rider < b.rider
	end)
	return list
end
