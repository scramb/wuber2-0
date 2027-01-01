-- "Ride": every driver on the board in the order of Core/Ranking.lua, and for the chosen one
-- why they stand there and every single vote.
local _, ns = ...
local L, UI, Board, Rider, Ratings, Ranking = ns.L, ns.UI, ns.Board, ns.Rider, ns.Ratings, ns.Ranking

local selected -- driver key

local STATES = {
	requested = "Asking %s ...", accepted = "%s has accepted. Your place in the queue: %d",
	invited = "%s has invited you. Accept the group invite.", summoning = "%s is summoning you. Accept the summon.",
}

local function choose(row)
	selected = row.item.key
	ns.Window.Refresh()
end

local function buildRow(row)
	local function column(x, width, font, justify)
		local t = UI.Text(row, font, justify)
		t:SetPoint("LEFT", x, 0)
		t:SetWidth(width)
		t:SetWordWrap(false)
		return t
	end
	row.rank = column(4, 24, nil, "RIGHT")
	row.name = column(34, 120, "GameFontHighlight")
	row.rating = column(158, 74)
	row.duty = column(236, 62)
	row.place = column(302, 130)
	row.price = column(436, 66, nil, "RIGHT")
	row.ride = UI.Button(row, 74, 20, L["Ride"], function() Rider.Request(row.item) end)
	row.ride:SetPoint("RIGHT", -3, 0)
	row:SetScript("OnClick", choose)
end

local function fillRow(row, d, i)
	row.rank:SetText(i)
	row.name:SetText(d.name)
	row.rating:SetText(UI.Rating(d.rating) .. " |cff999999(" .. d.votes .. ")|r")
	row.duty:SetText(ns.FormatDuration(ns.Now() - d.start))
	row.place:SetText(Board.PlaceText(d))
	row.price:SetText(ns.FormatMoney(d.price))
	row.ride.label:SetText(d.paused and L["Break"] or d.queue > 0 and L["Ride (%d)"]:format(d.queue) or L["Ride"])
	row.ride:SetOn(not Rider.ride and not d.paused and d.key ~= ns.MyKey())
end

-- The place in the list in one sentence, from the same comparison that made it.
function ns.WhyHere(list, i)
	local d, above = list[i], list[i - 1]
	if not above then
		if not list[2] then return L["The only driver on duty."] end
		local _, rule = Ranking.Above(d, list[2])
		return rule == "rating" and L["First: the highest rating."]
			or rule == "duty" and L["First: same rating as the next one, but longer on duty."]
			or L["First: same rating and duty time as the next one, sorted by name."]
	end
	local _, rule = Ranking.Above(above, d)
	if rule == "rating" and not d.rating then return L["Below %s: no votes yet."]:format(above.name) end
	return (rule == "rating" and L["Below %s: lower rating."] or rule == "duty" and L["Below %s: same rating, shorter on duty."]
		or L["Below %s: same rating and duty time, sorted by name."]):format(above.name)
end

local function build(page)
	page.status = UI.Text(page, "GameFontHighlight")
	page.status:SetPoint("TOPLEFT", 2, -4)
	page.status:SetPoint("TOPRIGHT", -110, -4)
	page.cancel = UI.Button(page, 100, 22, L["Cancel ride"], Rider.Cancel)
	page.cancel:SetPoint("TOPRIGHT", 0, 0)

	for _, head in ipairs({ { 34, "Driver" }, { 158, "Rating (votes)" }, { 236, "On duty" }, { 302, "Summons to" }, { 462, "Price" } }) do
		local t = UI.Text(page, "GameFontDisableSmall")
		t:SetPoint("TOPLEFT", head[1], -30)
		t:SetText(L[head[2]])
	end
	page.list = UI.List(page, 26, buildRow, fillRow)
	page.list:SetPoint("TOPLEFT", 0, -46)
	page.list:SetPoint("BOTTOMRIGHT", -24, 112)

	page.why = UI.Text(page, "GameFontNormal")
	page.why:SetPoint("BOTTOMLEFT", 2, 90)
	page.why:SetPoint("BOTTOMRIGHT", -24, 90)
	page.votes, page.votesContent = UI.Scroll(page)
	page.votes:SetPoint("TOPLEFT", page, "BOTTOMLEFT", 2, 84)
	page.votes:SetPoint("BOTTOMRIGHT", -24, 0)
	page.votesText = UI.Text(page.votesContent)
	page.votesText:SetPoint("TOPLEFT")
	page.votesText:SetPoint("TOPRIGHT")
	page.votesText:SetSpacing(3)
end

local function refresh(page)
	local list, ride = Board.List(), Rider.ride
	page.cancel:SetShown(ride ~= nil)
	if ride then
		page.status:SetText(L[STATES[ride.state]]:format(ride.name, ride.position or 1))
	elseif not ns.Network.listening then
		page.status:SetText(L["Connecting to the Wuber 2 channel ..."])
	else
		page.status:SetText(L["%d drivers on duty. All of them, best rated first."]:format(#list))
	end
	page.list:SetItems(list)

	local index
	for i, d in ipairs(list) do
		if d.key == selected then index = i end
	end
	if not index then
		page.why:SetText(L["Click a driver to see why they stand there and who gave which stars."])
		page.votesText:SetText("")
	else
		page.why:SetText(("%d. %s  -  %s"):format(index, list[index].name, ns.WhyHere(list, index)))
		local lines = {}
		for _, vote in ipairs(Ratings.List(Board.ratings, selected)) do
			lines[#lines + 1] = ("|cffffd100%d/5|r  %s"):format(vote.stars, Board.NameOf(vote.rider))
		end
		page.votesText:SetText(lines[1] and table.concat(lines, "\n") or L["No votes yet."])
	end
	page.votesContent:SetHeight(math.max(1, page.votesText:GetStringHeight()))
end

ns.Window.AddTab(L["Ride"], build, refresh)
