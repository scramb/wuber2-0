-- "How the ranking works": the rules, in the game, where the list is.
local _, ns = ...
local L, UI = ns.L, ns.UI

local function build(page)
	local scroll, content = UI.Scroll(page)
	scroll:SetPoint("TOPLEFT", 0, 0)
	scroll:SetPoint("BOTTOMRIGHT", -24, 0)
	page.text = UI.Text(content, "GameFontHighlight")
	page.text:SetPoint("TOPLEFT", 4, -2)
	page.text:SetPoint("TOPRIGHT", -4, -2)
	page.text:SetSpacing(4)
	page.text:SetText(L.RANKING_TEXT)
	page.content = content
end

ns.Window.AddTab(L["How the ranking works"], build, function(page)
	page.content:SetHeight(page.text:GetStringHeight() + 10)
end)
