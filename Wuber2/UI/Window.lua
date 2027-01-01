-- The window and its tabs. Each tab file calls Window.AddTab(title, build, refresh).
local _, ns = ...
local UI = ns.UI
local Window = { tabs = {} }
ns.Window = Window

local WIDTH, HEIGHT = 640, 480
local frame, current

function Window.AddTab(title, build, refresh)
	table.insert(Window.tabs, { title = title, build = build, refresh = refresh })
end

function Window.Refresh()
	if frame and frame:IsShown() then current.refresh(current.page) end
end

function Window.Select(index)
	for i, tab in ipairs(Window.tabs) do
		local on = i == index
		tab.page:SetShown(on)
		tab.mark:SetShown(on)
	end
	current = Window.tabs[index]
	current.refresh(current.page)
end

local function build()
	frame = CreateFrame("Frame", "Wuber2Window", UIParent)
	frame:SetSize(WIDTH, HEIGHT)
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("HIGH")
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame:SetMovable(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	UI.Fill(frame, UI.COLORS.back)
	table.insert(UISpecialFrames, "Wuber2Window") -- (Escape closes it)

	local title = UI.Text(frame, "GameFontNormalLarge")
	title:SetPoint("TOPLEFT", 14, -12)
	title:SetText("Wuber 2")
	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -2, -2)

	local width = (WIDTH - 20) / #Window.tabs
	for i, tab in ipairs(Window.tabs) do
		local b = UI.Button(frame, width - 4, 26, tab.title, function() Window.Select(i) end)
		b:SetPoint("TOPLEFT", 12 + (i - 1) * width, -42)
		tab.mark = b:CreateTexture(nil, "OVERLAY")
		tab.mark:SetPoint("BOTTOMLEFT")
		tab.mark:SetPoint("BOTTOMRIGHT")
		tab.mark:SetHeight(3)
		tab.mark:SetColorTexture(1, 0.82, 0, 1)
		tab.page = CreateFrame("Frame", nil, frame)
		tab.page:SetPoint("TOPLEFT", 12, -78)
		tab.page:SetPoint("BOTTOMRIGHT", -12, 12)
		tab.build(tab.page)
	end
	frame:Hide()
	frame:SetScript("OnShow", Window.Refresh)
	Window.Select(1)
end

function Window.Open(index)
	if not frame then build() end
	if index then Window.Select(index) end
	frame:Show()
end

function Window.Toggle()
	if frame and frame:IsShown() then frame:Hide() else Window.Open() end
end

for _, signal in ipairs({ "BOARD", "RIDE", "DRIVE", "TRIPS", "CONNECTED", "DISCONNECTED" }) do
	ns.Listen(signal, Window.Refresh)
end
-- A finished ride brings up the trips, where it can be rated.
ns.Listen("ARRIVED", function() Window.Open(3) end)
ns.Listen("READY", function() ns.Every(5, Window.Refresh) end) -- (duty times run on)
