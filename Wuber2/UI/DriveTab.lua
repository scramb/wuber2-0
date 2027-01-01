-- "Drive": on and off duty, price, queue and earnings.
local _, ns = ...
local L, UI, Driver = ns.L, ns.UI, ns.Driver

local STATES = { waiting = "waiting", invited = "invited", grouped = "in the group" }

local function buildRow(row)
	row.name = UI.Text(row, "GameFontHighlight")
	row.name:SetPoint("LEFT", 8, 0)
	row.state = UI.Text(row)
	row.state:SetPoint("LEFT", 260, 0)
	row.remove = UI.Button(row, 90, 20, L["Remove"], function() Driver.Remove(row.item.key) end)
	row.remove:SetPoint("RIGHT", -3, 0)
end

local function fillRow(row, rider, i)
	row.name:SetText(i .. ".  " .. rider.name)
	row.state:SetText(L[STATES[rider.state]])
end

local function savePrice(box)
	local copper = ns.ParseMoney(box:GetText())
	if copper then Driver.SetPrice(copper) else ns.Print(L["Type a price such as 1g 50s. 0 is free."]) end
	box:SetText("")
	box:ClearFocus()
end

local function build(page)
	page.duty = UI.Button(page, 160, 30, "", function()
		if Driver.OnDuty() then Driver.Stop() else Driver.Start() end
	end)
	page.duty:SetPoint("TOPLEFT", 0, 0)
	page.pause = UI.Button(page, 130, 30, "", Driver.TogglePause)
	page.pause:SetPoint("LEFT", page.duty, "RIGHT", 8, 0)
	page.status = UI.Text(page, "GameFontHighlight")
	page.status:SetPoint("LEFT", page.pause, "RIGHT", 12, 0)
	page.status:SetPoint("RIGHT", page, "TOPRIGHT", 0, -15)

	page.price = UI.Text(page, "GameFontHighlight")
	page.price:SetPoint("TOPLEFT", 2, -46)
	local box = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
	box:SetSize(90, 20)
	box:SetPoint("TOPLEFT", 210, -42)
	box:SetAutoFocus(false)
	box:SetMaxLetters(20)
	box:SetScript("OnEnterPressed", savePrice)
	box:SetScript("OnEscapePressed", box.ClearFocus)
	local save = UI.Button(page, 110, 22, L["Set price"], function() savePrice(box) end)
	save:SetPoint("LEFT", box, "RIGHT", 8, 0)
	page.earned = UI.Text(page, "GameFontHighlight", "RIGHT")
	page.earned:SetPoint("TOPRIGHT", 0, -46)

	local hint = UI.Text(page, "GameFontDisableSmall")
	hint:SetPoint("TOPLEFT", 2, -74)
	hint:SetPoint("TOPRIGHT", 0, -74)
	hint:SetText(L["Riders are summoned to where you stand. You need two more players in your group to click the portal. Riders are invited by themselves, in the order they asked."])
	page.list = UI.List(page, 26, buildRow, fillRow)
	page.list:SetPoint("TOPLEFT", 0, -108)
	page.list:SetPoint("BOTTOMRIGHT", -24, 0)
end

local function refresh(page)
	local duty = ns.char.duty
	page.duty.label:SetText(duty and L["Go off duty"] or L["Go on duty"])
	page.pause.label:SetText(duty and duty.paused and L["End break"] or L["Take a break"])
	page.pause:SetOn(duty ~= nil)
	page.status:SetText(not duty and L["Off duty"]
		or (duty.paused and L["On a break, on duty for %s"] or L["On duty for %s"]):format(ns.FormatDuration(ns.Now() - duty.start)))
	page.price:SetText(L["Your price: %s"]:format(ns.FormatMoney(ns.char.price)))
	page.earned:SetText(L["Earned: %s"]:format(ns.char.earned > 0 and ns.FormatMoney(ns.char.earned) or "0"))
	page.list:SetItems(Driver.queue)
end

ns.Window.AddTab(L["Drive"], build, refresh)
