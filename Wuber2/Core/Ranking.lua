-- THE RANKING. All of it: no other file decides who stands where.
--
--  1. The higher rating stands higher. Drivers without a single vote come after all rated ones.
--  2. Same rating: whoever has been on duty longer stands higher.
--  3. Same rating and the same second: by name, so that the order never flickers.
--
-- A driver is compared by .rating, .start and .key and by nothing else. Price, place, queue,
-- pause, number of votes, favourites, guild, the addon's author: none of it is looked at here.
-- There is no setting, no list of names and no message that changes this order.
-- tests/ranking_test.lua fails if this function ever reads any other field.
local _, ns = ...
local Ranking = {}
ns.Ranking = Ranking

-- Is a above b? And which rule decided: "rating", "duty" or "name".
function Ranking.Above(a, b)
	local ra, rb = a.rating or 0, b.rating or 0 -- (a vote is at least 1 star, so 0 is below every rating)
	if ra ~= rb then return ra > rb, "rating" end
	if a.start ~= b.start then return a.start < b.start, "duty" end
	return a.key < b.key, "name"
end

-- A new, sorted list. Nobody is left out.
function Ranking.Sort(drivers)
	local list = {}
	for _, d in pairs(drivers) do list[#list + 1] = d end
	table.sort(list, function(a, b) return (Ranking.Above(a, b)) end)
	return list
end
