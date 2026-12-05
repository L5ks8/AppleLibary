--!nocheck
-- Components/Tab.lua: Floating sidebar tab button + deterministic CanvasSize scrollable page

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Section = require("Components/Section")

local Tab = {}
Tab.__index = Tab

function Tab.New(windowObj, cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Tab")
	local subtitle = tostring(cfg.Subtitle or cfg.Description or "Configure module controls and presets")
	local order = windowObj:_nextTabOrder()

	local navButton = InstanceUtil.Create("TextButton", {
		Name = "Nav_" .. title,
		Size = UDim2.new(1, -2, 0, 34),
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = order,
		ZIndex = 13,
		Parent = windowObj.NavList,
	})
	InstanceUtil.AddCorner(navButton, 10)

	local activePill = InstanceUtil.Create("Frame", {
		Name = "ActivePill",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = navButton,
	})
	InstanceUtil.AddCorner(activePill, 10)
	local pillStroke = InstanceUtil.AddStroke(activePill, Color3.new(1, 1, 1), 1, 1)
	Themes.Bind(activePill, { BackgroundColor3 = "ControlBg" })
	Themes.Bind(pillStroke, { Color = "SpecularStroke" })

	local activeBar = InstanceUtil.Create("Frame", {
		Name = "AccentBar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.new(0, 3, 0, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 15,
		Parent = navButton,
	})
	InstanceUtil.AddCorner(activeBar, 2)
	Themes.Bind(activeBar, { BackgroundColor3 = "Accent" })

	local titleLabel = InstanceUtil.Create("TextLabel", {
		Name = "TabLabel",
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 15,
		Parent = navButton,
	})

	-- Explicit CanvasSize synced with UIListLayout.AbsoluteContentSize avoids AutomaticCanvasSize bugs
	local page = InstanceUtil.Create("ScrollingFrame", {
		Name = "Page_" .. title,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		ZIndex = 18,
		Parent = windowObj.PageContainer,
	})
	Themes.Bind(page, { ScrollBarImageColor3 = "ScrollBar" })
	InstanceUtil.AddPadding(page, 4, 10, 18, 6)
	local pageList = InstanceUtil.AddListLayout(page, 12, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)

	local function syncCanvas()
		if page.Parent then
			page.CanvasSize = UDim2.new(0, 0, 0, pageList.AbsoluteContentSize.Y + 26)
		end
	end

	local self = setmetatable({
		Window = windowObj,
		Title = title,
		Subtitle = subtitle,
		NavButton = navButton,
		ActivePill = activePill,
		ActiveStroke = pillStroke,
		ActiveBar = activeBar,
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
			titleLabel.TextColor3 = theme.TextPrimary
			activePill.BackgroundTransparency = 0.14
			pillStroke.Transparency = 0.80
			activeBar.BackgroundTransparency = 0
		elseif isHover then
			titleLabel.TextColor3 = theme.TextPrimary
			activePill.BackgroundTransparency = 0.55
			pillStroke.Transparency = 0.92
			activeBar.BackgroundTransparency = 1
		else
			titleLabel.TextColor3 = theme.TextSecondary
			activePill.BackgroundTransparency = 1
			pillStroke.Transparency = 1
			activeBar.BackgroundTransparency = 1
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
			Spring.Tween(activePill, { BackgroundTransparency = 0.55 }, "Fast")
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
