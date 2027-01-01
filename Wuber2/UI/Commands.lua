-- /wuber2 and the minimap button.
local _, ns = ...
local L = ns.L

SLASH_WUBERTWO1, SLASH_WUBERTWO2 = "/wuber2", "/w2"
SlashCmdList.WUBERTWO = function(text)
	text = (text or ""):lower():match("^%s*(.-)%s*$")
	if text == "drive" then
		ns.Window.Open(2)
	elseif text == "ranking" then
		ns.Window.Open(4)
	elseif text == "minimap" then
		ns.char.hideMinimap = not ns.char.hideMinimap or nil
		ns.minimapButton:SetShown(not ns.char.hideMinimap)
	else
		ns.Window.Toggle()
	end
end

ns.Listen("READY", function()
	local b = CreateFrame("Button", "Wuber2MinimapButton", Minimap)
	ns.minimapButton = b
	b:SetSize(28, 28)
	b:SetFrameStrata("MEDIUM")
	b:SetFrameLevel(8)
	local icon = b:CreateTexture(nil, "ARTWORK")
	icon:SetAllPoints()
	icon:SetTexture("Interface\\Icons\\Spell_Shadow_Twilight")
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

	local function place()
		local angle = math.rad(ns.char.minimapAngle or 200)
		local radius = Minimap:GetWidth() / 2 + 8
		b:ClearAllPoints()
		b:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
	end
	b:RegisterForDrag("LeftButton")
	b:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local x, y = GetCursorPosition()
			local scale = Minimap:GetEffectiveScale()
			ns.char.minimapAngle = math.deg(math.atan2(y / scale - my, x / scale - mx))
			place()
		end)
	end)
	b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	b:SetScript("OnClick", ns.Window.Toggle)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("Wuber 2")
		GameTooltip:AddLine(L["Click to open, drag to move."], 1, 1, 1)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	b:SetShown(not ns.char.hideMinimap)
	place()
end)
