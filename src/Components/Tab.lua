--!nocheck
-- Components/Tab.lua: 1:1 macOS System Settings 28px sidebar item & scrollable GroupedFormStyle pane

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Section = require("Components/Section")

local Tab = {}
Tab.__index = Tab

function Tab.New(windowObj, cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Tab")
	local order = windowObj:_nextTabOrder()

	-- Authentic 28px macOS System Settings sidebar row (Radius = 6, zero stroke/bar clutter)
	local navButton = InstanceUtil.Create("TextButton", {
		Name = "Nav_" .. title,
		Size = UDim2.new(1, 0, 0, 28),
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = order,
		ZIndex = 13,
		Parent = windowObj.NavList,
	})

	local activePill = InstanceUtil.Create("Frame", {
		Name = "ActivePill",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = navButton,
	})
	InstanceUtil.AddCorner(activePill, 6)
	Themes.Bind(activePill, { BackgroundColor3 = "SidebarActiveBg" })

	local titleLabel = InstanceUtil.Create("TextLabel", {
		Name = "TabLabel",
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -18, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 15,
		Parent = navButton,
	})

	-- Explicit CanvasSize synced with UIListLayout.AbsoluteContentSize (prevents overlap)
	local page = InstanceUtil.Create("ScrollingFrame", {
		Name = "Page_" .. title,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageTransparency = 0.55,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		ZIndex = 18,
		Parent = windowObj.PageContainer,
	})
	Themes.Bind(page, { ScrollBarImageColor3 = "ScrollBar" })
	InstanceUtil.AddPadding(page, 18, 20, 22, 20)
	local pageList = InstanceUtil.AddListLayout(page, 18, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)

	local function syncCanvas()
		if page.Parent then
			page.CanvasSize = UDim2.new(0, 0, 0, pageList.AbsoluteContentSize.Y + 40)
		end
	end

	local self = setmetatable({
		Window = windowObj,
		Title = title,
		NavButton = navButton,
		ActivePill = activePill,
		TitleLabel = titleLabel,
		Page = page,
		PageList = pageList,
		Selected = false,
		_sectionOrder = 0,
		_syncCanvas = syncCanvas,
	}, Tab)

	local function refreshColors(isSelected, isHover)
		local theme = Themes.Get()
		if isSelected then
			titleLabel.TextColor3 = theme.SidebarActiveText
			titleLabel.Font = Enum.Font.GothamSemibold
			activePill.BackgroundTransparency = theme.SidebarActiveTrans
		elseif isHover then
			titleLabel.TextColor3 = theme.TextPrimary
			titleLabel.Font = Enum.Font.GothamMedium
			activePill.BackgroundTransparency = 0.72
		else
			titleLabel.TextColor3 = theme.TextSecondary
			titleLabel.Font = Enum.Font.GothamMedium
			activePill.BackgroundTransparency = 1
		end
	end

	self._refreshVisual = function(isHover)
		refreshColors(self.Selected, isHover)
	end

	windowObj.Trove:Add(Themes.OnChanged(function()
		refreshColors(self.Selected, false)
	end))

	windowObj.Trove:Connect(pageList:GetPropertyChangedSignal("AbsoluteContentSize"), syncCanvas)
	windowObj.Trove:Connect(page:GetPropertyChangedSignal("CanvasPosition"), function()
		if windowObj.CloseActivePopover then
			windowObj:CloseActivePopover()
		end
	end)

	windowObj.Trove:Connect(navButton.MouseEnter, function()
		if not self.Selected then
			Spring.Tween(activePill, { BackgroundTransparency = 0.72 }, "Fast")
			titleLabel.TextColor3 = Themes.Get().TextPrimary
		end
	end)

	windowObj.Trove:Connect(navButton.MouseLeave, function()
		if not self.Selected then
			Spring.Tween(activePill, { BackgroundTransparency = 1 }, "Fast")
			titleLabel.TextColor3 = Themes.Get().TextSecondary
		end
	end)

	windowObj.Trove:Connect(navButton.MouseButton1Click, function()
		windowObj:SelectTab(self)
	end)

	refreshColors(false, false)
	return self
end

function Tab:_nextOrder()
	self._sectionOrder += 1
	return self._sectionOrder
end

function Tab:SetSelected(selected)
	self.Selected = selected
	self.Page.Visible = selected
	self._refreshVisual(false)
	if selected and self._syncCanvas then
		self._syncCanvas()
	end
end

function Tab:AddSection(cfg)
	return Section.New(self, cfg)
end

return Tab
