-- A few plain building blocks: panels, text, buttons and a scrolling list.
local _, ns = ...
local UI = {}
ns.UI = UI

UI.COLORS = {
	back = { 0.07, 0.06, 0.10, 0.96 }, row = { 1, 1, 1, 0.04 }, over = { 0.62, 0.48, 1, 0.16 },
	button = { 0.36, 0.25, 0.66, 1 }, buttonOver = { 0.46, 0.34, 0.80, 1 }, off = { 0.22, 0.20, 0.27, 1 },
}

function UI.Fill(frame, color, layer)
	local t = frame:CreateTexture(nil, layer or "BACKGROUND")
	t:SetAllPoints()
	t:SetColorTexture(unpack(color))
	return t
end

function UI.Text(parent, font, justify)
	local t = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
	t:SetJustifyH(justify or "LEFT")
	return t
end

function UI.Button(parent, width, height, text, onClick)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(width, height)
	b.fill = UI.Fill(b, UI.COLORS.button)
	b.label = UI.Text(b, "GameFontHighlight", "CENTER")
	b.label:SetPoint("LEFT", 4, 0)
	b.label:SetPoint("RIGHT", -4, 0)
	b.label:SetWordWrap(false)
	b.label:SetText(text)
	b:SetScript("OnEnter", function(self)
		if self:IsEnabled() then self.fill:SetColorTexture(unpack(UI.COLORS.buttonOver)) end
	end)
	b:SetScript("OnLeave", function(self)
		self.fill:SetColorTexture(unpack(self:IsEnabled() and UI.COLORS.button or UI.COLORS.off))
	end)
	b:SetScript("OnClick", onClick)
	function b:SetOn(on)
		self:SetEnabled(on)
		self.fill:SetColorTexture(unpack(on and UI.COLORS.button or UI.COLORS.off))
	end
	return b
end

-- A scrolling area whose content frame is as wide as the area. Returns scroll, content.
function UI.Scroll(parent)
	local scroll = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(1, 1)
	scroll:SetScrollChild(content)
	scroll:SetScript("OnSizeChanged", function(_, width) content:SetWidth(width) end)
	return scroll, content
end

-- Rows that are made once and reused. build(row) makes the widgets, fill(row, item, i) writes them.
function UI.List(parent, rowHeight, build, fill)
	local scroll, content = UI.Scroll(parent)
	local rows = {}
	function scroll:SetItems(items)
		for i, item in ipairs(items) do
			local row = rows[i]
			if not row then
				row = CreateFrame("Button", nil, content)
				row:SetHeight(rowHeight - 2)
				row:SetPoint("TOPLEFT", 0, -(i - 1) * rowHeight)
				row:SetPoint("TOPRIGHT", 0, -(i - 1) * rowHeight)
				UI.Fill(row, UI.COLORS.row)
				UI.Fill(row, UI.COLORS.over, "HIGHLIGHT")
				build(row)
				rows[i] = row
			end
			row.item = item
			fill(row, item, i)
			row:Show()
		end
		for i = #items + 1, #rows do rows[i]:Hide() end
		content:SetHeight(math.max(1, #items * rowHeight))
	end
	return scroll
end

-- "4.83" from hundredths.
function UI.Rating(hundredths)
	return hundredths and ("|cffffd100%.2f|r"):format(hundredths / 100) or "|cff999999" .. ns.L["new"] .. "|r"
end

-- Five star buttons. onRate(stars) is called on a click; :SetStars(n) lights them.
function UI.Stars(parent, size, onRate)
	local box = CreateFrame("Frame", nil, parent)
	box:SetSize(size * 5, size)
	local stars = {}
	for i = 1, 5 do
		local b = CreateFrame("Button", nil, box)
		b:SetSize(size, size)
		b:SetPoint("LEFT", (i - 1) * size, 0)
		b.tex = b:CreateTexture(nil, "ARTWORK")
		b.tex:SetAllPoints()
		b.tex:SetTexture("Interface\\Common\\ReputationStar")
		b.tex:SetTexCoord(0, 0.5, 0, 0.5)
		b:SetScript("OnClick", function() onRate(i) end)
		b:SetScript("OnEnter", function() box:Light(i) end)
		b:SetScript("OnLeave", function() box:Light(box.given) end)
		stars[i] = b
	end
	function box:Light(n)
		for i, b in ipairs(stars) do
			local on = i <= (n or 0)
			b.tex:SetDesaturated(not on)
			b.tex:SetAlpha(on and 1 or 0.35)
		end
	end
	function box:SetStars(n)
		box.given = n
		box:Light(n)
	end
	return box
end
