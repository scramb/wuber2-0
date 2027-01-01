-- The one button that casts. Only a click of the player may cast, through a secure button, and a
-- secure button may not change in combat. It stands alone on the screen: inside the window it
-- would lock the whole window in a fight.
local _, ns = ...
local Driver, L = ns.Driver, ns.L

local button, shownFor

local function ritualName()
	return (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(ns.RITUAL_OF_SUMMONING))
		or (GetSpellInfo and GetSpellInfo(ns.RITUAL_OF_SUMMONING)) or "Ritual of Summoning"
end

local function update()
	if not button or InCombatLockdown() then return end
	local rider, unit = Driver.Next()
	shownFor = rider
	if rider then
		button:SetAttribute("macrotext", "/target [@" .. unit .. "]\n/cast " .. ritualName())
		button.label:SetText(L["Summon %s"]:format(rider.name))
	else
		button:SetAttribute("macrotext", "")
		button.label:SetText(L["Nobody to summon"])
	end
	button:SetShown(Driver.OnDuty())
end

ns.Listen("READY", function()
	button = CreateFrame("Button", "Wuber2SummonButton", UIParent, "SecureActionButtonTemplate")
	button:SetSize(200, 34)
	button:SetPoint("CENTER", 0, -220)
	button:SetMovable(true)
	button:SetClampedToScreen(true)
	button:RegisterForClicks("LeftButtonUp")
	button:SetAttribute("useOnKeyDown", false)
	button:SetAttribute("type", "macro")
	button:RegisterForDrag("LeftButton")
	button:SetScript("OnDragStart", function(self) if not InCombatLockdown() then self:StartMoving() end end)
	button:SetScript("OnDragStop", function(self) if not InCombatLockdown() then self:StopMovingOrSizing() end end)
	ns.UI.Fill(button, ns.UI.COLORS.button)
	ns.UI.Fill(button, ns.UI.COLORS.over, "HIGHLIGHT")
	button.label = ns.UI.Text(button, "GameFontHighlight", "CENTER")
	button.label:SetAllPoints()
	button:SetScript("PreClick", update)
	button:SetScript("PostClick", function() if shownFor then Driver.Summoning(shownFor) end end)
	button:Hide()
	update()
end)
ns.Listen("DRIVE", update)
ns.On("GROUP_ROSTER_UPDATE", update)
ns.On("PLAYER_REGEN_ENABLED", update)
-- Party numbers can move during a fight: a click must not summon the wrong player.
ns.On("PLAYER_REGEN_DISABLED", function()
	if not button or InCombatLockdown() then return end
	button:SetAttribute("macrotext", "")
	shownFor = nil
end)
