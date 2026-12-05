--!nocheck
-- Components/Tab.lua: 1:1 macOS System Settings 28px sidebar item & scrollable GroupedFormStyle pane

local InstanceUtil = require("Utils/Instance")
local Pointer = require("Utils/Pointer")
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
	Pointer.Bind(navButton, "PointingHand")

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

	-- One font weight for every state (no width jump on select), animated pill, near-invisible hover
	local function refreshColors(isSelected, isHover, animate)
		local theme = Themes.Get()
		local pillTrans, textColor
		if isSelected then
			pillTrans = theme.SidebarActiveTrans
			textColor = theme.SidebarActiveText
		elseif isHover then
			pillTrans = theme.SidebarHoverTrans or 0.86
			textColor = theme.TextPrimary
		else
			pillTrans = 1
			textColor = theme.TextSecondary
		end
		if animate then
			Spring.Tween(activePill, { BackgroundTransparency = pillTrans }, "Fast")
			Spring.Tween(titleLabel, { TextColor3 = textColor }, "Fast")
		else
			Spring.Stop(activePill)
			Spring.Stop(titleLabel)
			activePill.BackgroundTransparency = pillTrans
			titleLabel.TextColor3 = textColor
		end
	end

	self._refreshVisual = function(isHover, animate)
		refreshColors(self.Selected, isHover, animate)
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
			refreshColors(false, true, true)
		end
	end)

	windowObj.Trove:Connect(navButton.MouseLeave, function()
		if not self.Selected then
			refreshColors(false, false, true)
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
	self._refreshVisual(false, true)
	if selected and self._syncCanvas then
		self._syncCanvas()
	end
end

function Tab:AddSection(cfg)
	return Section.New(self, cfg)
end

return Tab
