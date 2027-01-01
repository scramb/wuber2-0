-- "Trips": the finished rides, and the stars for their drivers.
local _, ns = ...
local L, UI = ns.L, ns.UI

local function buildRow(row)
	row.when = UI.Text(row)
	row.when:SetPoint("LEFT", 8, 0)
	row.name = UI.Text(row, "GameFontHighlight")
	row.name:SetPoint("LEFT", 90, 0)
	row.place = UI.Text(row)
	row.place:SetPoint("LEFT", 230, 0)
	row.place:SetWidth(170)
	row.place:SetWordWrap(false)
	row.price = UI.Text(row, nil, "RIGHT")
	row.price:SetPoint("RIGHT", -120, 0)
	row.stars = UI.Stars(row, 20, function(stars) ns.Rider.Rate(row.item, stars) end)
	row.stars:SetPoint("RIGHT", -6, 0)
end

local function fillRow(row, trip)
	row.when:SetText(date("%d.%m. %H:%M", trip.at))
	row.name:SetText(trip.name)
	row.place:SetText(trip.place)
	row.price:SetText(ns.FormatMoney(trip.price))
	row.stars:SetStars(ns.char.votes[trip.key])
end

local function build(page)
	local hint = UI.Text(page, "GameFontHighlight")
	hint:SetPoint("TOPLEFT", 2, -2)
	hint:SetPoint("TOPRIGHT", 0, -2)
	hint:SetText(L["Rate your driver. You have one vote per driver and can change it here. Everybody sees your name and your stars."])
	page.list = UI.List(page, 28, buildRow, fillRow)
	page.list:SetPoint("TOPLEFT", 0, -40)
	page.list:SetPoint("BOTTOMRIGHT", -24, 0)
end

ns.Window.AddTab(L["Trips"], build, function(page) page.list:SetItems(ns.char.trips) end)
