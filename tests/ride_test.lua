-- Whole clients against each other: booking, riding, rating, and attempts to cheat.
local Game = require("game")
local LOCK = { class = "WARLOCK" }

local function login(name, options, saved, reload)
	local c = Game.Login(name, options, saved, reload)
	Game.Run(15)
	return c
end
local function names(client)
	local list = {}
	for _, d in ipairs(client.ns.Board.List()) do list[#list + 1] = d.name end
	return table.concat(list, ", ")
end
local function driver(client, name) return client.ns.Board.drivers[name:lower()] end

-- A full ride with everything both sides see on the way.
local function ride(lock, rider, stars)
	rider.ns.Rider.Request(driver(rider, lock.name))
	Game.Run(8)
	equal(lock.invited, rider.name, "invited")
	equal(rider.ns.Rider.ride.state, "invited")
	Game.Group(lock, rider)
	local button = lock.env.Wuber2SummonButton
	button.scripts.PreClick(button)
	equal(button.attributes.macrotext, "/target [@party1]\n/cast Ritual of Summoning")
	button.scripts.PostClick(button)
	Game.Run(3)
	equal(rider.ns.Rider.ride.state, "summoning")
	rider.env.C_SummonInfo.ConfirmSummon()
	Game.Run(3)
	equal(rider.ns.Rider.ride, nil)
	equal(#lock.ns.Driver.queue, 0, "queue")
	if stars then rider.ns.Rider.Rate(rider.ns.char.trips[1], stars) end
	Game.Group(lock)
	Game.Group(rider)
	Game.Run(3)
end

test("from going on duty to five stars", function()
	local lock, rider, third = login("Gul Dan", LOCK), login("Anna Blum"), login("Third Person")
	lock.ns.Driver.Start()
	Game.Run(5)
	equal(names(rider), "Gul Dan")
	equal(driver(rider, "Gul Dan").rating, nil)
	ride(lock, rider, 5)
	for _, c in ipairs({ lock, rider, third }) do equal(driver(c, "Gul Dan").rating, 500, c.name) end
	third.ns.Window.Open(1) -- the window draws without an error
	third.ns.Window.Select(4)
	rider.ns.Window.Open(3)
	lock.ns.Window.Open(2)
	rider.ns.Rider.Rate(rider.ns.char.trips[1], 3)
	Game.Run(3)
	equal(driver(third, "Gul Dan").rating, 300)
	equal(driver(third, "Gul Dan").votes, 1)
end)

test("best rated first, then longest on duty, and everybody is listed", function()
	local a, b, c = login("Lock Aaa", LOCK), login("Lock Bbb", LOCK), login("Lock Ccc", LOCK)
	local rider = login("Anna Blum")
	for _, l in ipairs({ a, b, c }) do l.ns.Driver.Start() Game.Run(20) end
	equal(names(rider), "Lock Aaa, Lock Bbb, Lock Ccc")
	ride(c, rider, 5)
	equal(names(rider), "Lock Ccc, Lock Aaa, Lock Bbb")
	ride(b, rider, 5)
	equal(names(rider), "Lock Bbb, Lock Ccc, Lock Aaa")
	equal(rider.ns.WhyHere(rider.ns.Board.List(), 2), "Below Lock Bbb: same rating, shorter on duty.")
	b.ns.Driver.SetPrice(1)
	b.ns.Driver.TogglePause()
	Game.Run(15)
	equal(names(rider), "Lock Bbb, Lock Ccc, Lock Aaa", "price and breaks change nothing")
	equal(names(a), names(rider), "a driver sees the same list")
end)

test("nobody can vote for themselves or for others", function()
	local lock, rider = login("Gul Dan", LOCK), login("Anna Blum")
	lock.ns.Driver.Start()
	Game.Run(5)
	Game.Deliver(lock, "R;Gul Dan;5", "CHANNEL")
	Game.Deliver(lock, "R;gul-dan;5", "CHANNEL")
	equal(driver(rider, "Gul Dan").votes, 0)
	Game.Deliver(rider, "R;Gul Dan;5", "WHISPER", lock.name)
	equal(driver(lock, "Gul Dan").votes, 0, "a vote has to be public")
	for _ = 1, 10 do Game.Deliver(rider, "R;Gul Dan;1", "CHANNEL") end
	equal(driver(lock, "Gul Dan").votes, 1)
	equal(driver(lock, "Gul Dan").rating, 100)
end)

test("a claimed duty time is checked against what was heard", function()
	local honest, liar, rider = login("Honest Lock", LOCK), login("Liar Lock", LOCK), login("Anna Blum")
	honest.ns.Driver.Start()
	Game.Run(3600)
	liar.ns.Driver.Start()
	liar.ns.char.duty.start = Game.time - 20000
	Game.Run(70)
	equal(names(rider), "Honest Lock, Liar Lock")
end)

test("the shift survives a /reload and ends with a logout", function()
	local lock, rider = login("Gul Dan", LOCK), login("Anna Blum")
	lock.ns.Driver.Start()
	local start = Game.time
	Game.Run(600)
	lock = login("Gul Dan", LOCK, Game.Logout(lock), true)
	Game.Run(20)
	equal(driver(rider, "Gul Dan").start, start)
	lock = login("Gul Dan", LOCK, Game.Logout(lock))
	equal(lock.ns.Driver.OnDuty(), false)
	Game.Run(300)
	equal(names(rider), "")
end)

test("votes are kept, and newcomers hear them", function()
	local lock, rider = login("Gul Dan", LOCK), login("Anna Blum")
	lock.ns.Driver.Start()
	Game.Run(5)
	ride(lock, rider, 4)
	local late = login("Late Comer")
	Game.Run(400)
	equal(driver(late, "Gul Dan").rating, 400)
	late = login("Late Comer", nil, Game.Logout(late))
	Game.Run(15)
	equal(driver(late, "Gul Dan").rating, 400)
end)

test("no answer, refusal, cancelling", function()
	local lock, rider = login("Gul Dan", LOCK), login("Anna Blum")
	lock.ns.Driver.Start()
	Game.Run(5)
	local gul = driver(rider, "Gul Dan")
	rider.ns.Rider.Request({ key = "nobody here", name = "Nobody Here", address = "Nobody Here", price = 1, mapID = 0, place = "" })
	Game.Run(40)
	equal(rider.ns.Rider.ride, nil)
	gul.price = 1 -- (an old price on the rider's screen)
	rider.ns.Rider.Request(gul)
	Game.Run(5)
	equal(rider.ns.Rider.ride, nil)
	equal(#lock.ns.Driver.queue, 0)
	gul.price = 10000
	rider.ns.Rider.Request(gul)
	Game.Run(5)
	rider.ns.Rider.Cancel()
	Game.Run(5)
	equal(#lock.ns.Driver.queue, 0)
end)

test("the queue keeps its order, a full group waits", function()
	local lock = login("Gul Dan", LOCK)
	local riders = {}
	for i = 1, 6 do riders[i] = login("Rider No" .. ("abcdef"):sub(i, i)) end
	lock.ns.Driver.Start()
	Game.Run(12)
	for _, r in ipairs(riders) do r.ns.Rider.Request(driver(r, "Gul Dan")) Game.Run(2) end
	Game.Run(10)
	local states = {}
	for i, r in ipairs(lock.ns.Driver.queue) do states[i] = r.state equal(r.name, riders[i].name) end
	equal(table.concat(states, " "), "invited invited invited invited waiting waiting")
end)

test("a busy game does not lose messages", function()
	local lock, rider = login("Gul Dan", LOCK), login("Anna Blum")
	lock.throttled = true
	lock.ns.Driver.Start()
	Game.Run(20)
	equal(names(rider), "")
	lock.throttled = false
	Game.Run(5)
	equal(names(rider), "Gul Dan")
end)

test("the summon button is left alone in combat", function()
	local lock = login("Gul Dan", LOCK)
	lock.ns.Driver.Start()
	Game.Event(lock, "PLAYER_REGEN_DISABLED")
	lock.combat = true
	lock.ns.Driver.TogglePause()
	Game.Event(lock, "GROUP_ROSTER_UPDATE")
	Game.Run(10)
end)

test("earnings count the gold of riders only", function()
	local lock, rider = login("Gul Dan", LOCK), login("Anna Blum")
	lock.ns.Driver.Start()
	Game.Run(5)
	ride(lock, rider)
	for _, who in ipairs({ "Anna Blum", "Some Stranger" }) do
		lock.trading, lock.tradeMoney = who, 10000
		Game.Event(lock, "TRADE_SHOW")
		Game.Event(lock, "TRADE_ACCEPT_UPDATE", 1, 1)
		Game.Event(lock, "UI_INFO_MESSAGE", 1, "Trade complete.")
	end
	equal(lock.ns.char.earned, 10000)
end)

test("the two factions do not hear each other, and German loads", function()
	local lock, ally = login("Gul Dan", LOCK), login("Anna Blum", { faction = "Alliance", locale = "deDE" })
	lock.ns.Driver.Start()
	Game.Run(70)
	equal(names(ally), "")
	ally.ns.Window.Open(4)
end)

test("only a Warlock can go on duty", function()
	local c = login("Anna Blum")
	c.ns.Driver.Start()
	equal(c.ns.Driver.OnDuty(), false)
end)

test("prices", function()
	local ns = login("Anna Blum").ns
	equal(ns.ParseMoney("1g 50s"), 15000)
	equal(ns.ParseMoney("2"), 20000)
	equal(ns.ParseMoney("0"), 0)
	for _, bad in ipairs({ "", "abc", "-1", "1x", "999999g" }) do equal(ns.ParseMoney(bad), nil, bad) end
end)
