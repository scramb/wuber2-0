local ns = {}
assert(loadfile("Wuber2/Core/Protocol.lua"))("Wuber2", ns)
local P = ns.Protocol

test("an announcement comes back as it was sent", function()
	local d = P.ReadDuty(P.Split(P.Duty({ start = 123, price = 15000, mapID = 1454, queue = 2, place = "Tal; der |cffStärke" })))
	equal(d.start, 123) equal(d.price, 15000) equal(d.mapID, 1454) equal(d.queue, 2)
	equal(d.paused, false) equal(d.place, "Tal der cffStärke")
end)
test("broken announcements are dropped", function()
	for _, text in ipairs({ "D", "D;1", "D;2;o;1;1;1;1;x", "D;1;x;1;1;1;1;x", "D;1;o;nan;1;1;1;x", "D;1;o;1;-5;1;1;x",
		"D;1;o;1;1e3;1;1;x", "D;1;o;1;999999999999;1;1;x" }) do
		equal(P.ReadDuty(P.Split(text)), nil, text)
	end
end)
test("text is never cut inside a letter", function()
	equal(P.CleanText("aäää", 4), "aä")
	equal(P.CleanText("aäää", 5), "aää")
end)
test("many ratings are split into messages that fit, none is lost", function()
	local votes, back = {}, 0
	for i = 1, 60 do votes[i] = { "Somebody Longname" .. i, i % 5 + 1 } end
	for _, text in ipairs(P.Ratings(votes)) do
		assert(#text <= P.MAX_BYTES)
		for _, v in ipairs(P.ReadRatings(P.Split(text))) do
			back = back + 1
			equal(v[1], votes[back][1]) equal(v[2], votes[back][2])
		end
	end
	equal(back, 60)
end)
test("impossible stars are not read", function()
	equal(#P.ReadRatings(P.Split("R;A;0;B;6;C;99;D;x;E;5;F")), 1)
end)
