--!nocheck
-- Components/Tab.lua: 1:1 macOS System Settings sidebar item, collapsible groups & indented sub-tabs

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Section = require("Components/Section")

local Tab = {}
Tab.__index = Tab

function Tab.New(windowObj, cfg, parentTab)
	cfg = cfg or {}
	local isSub = parentTab ~= nil
	local isGroupOnly = (not isSub) and (cfg.IsGroup == true or cfg.Group == true or cfg.Selectable == false)
	local title = tostring(cfg.Title or cfg.Name or "Tab")

	local order
	local navParent
	local rowHeight = isSub and 26 or 28
	if isSub then
		order = parentTab:_nextSubOrder()
		local subBox = parentTab:_ensureSubContainer()
		navParent = subBox.ListHolder
	else
		order = windowObj:_nextTabOrder() * 100
		navParent = windowObj.NavList
	end

	-- Authentic macOS sidebar row (no gear/settings icon clutter)
	local navButton = InstanceUtil.Create("TextButton", {
		Name = (isSub and "SubNav_" or "Nav_") .. title,
		Size = UDim2.new(1, 0, 0, rowHeight),
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = order,
		ZIndex = 13,
		Parent = navParent,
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

	local labelPadLeft = isSub and 9 or 10
	local titleLabel = InstanceUtil.Create("TextLabel", {
		Name = "TabLabel",
		Position = UDim2.new(0, labelPadLeft, 0, 0),
		Size = UDim2.new(1, -(labelPadLeft + 10), 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = title,
		TextSize = isSub and 12 or 13,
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
		ParentTab = parentTab,
		Title = title,
		IsSubTab = isSub,
		IsGroupOnly = isGroupOnly,
		Expanded = cfg.Expanded == true,
		SubTabs = {},
		NavButton = navButton,
		ActivePill = activePill,
		TitleLabel = titleLabel,
		Page = page,
		PageList = pageList,
		Selected = false,
		_baseOrder = order,
		_subOrder = 0,
		_sectionOrder = 0,
		_expandToken = 0,
		_syncCanvas = syncCanvas,
		_chevronHolder = nil,
		_chevronParts = nil,
		_subBox = nil,
	}, Tab)

	local function refreshColors(isSelected, isHover, animate)
		local theme = Themes.Get()
		local pillTrans, textColor, chevronColor
		if isSelected then
			pillTrans = theme.SidebarActiveTrans
			textColor = theme.SidebarActiveText
			chevronColor = theme.SidebarActiveText
		elseif isHover then
			pillTrans = theme.SidebarHoverTrans or 0.86
			textColor = theme.TextPrimary
			chevronColor = theme.TextPrimary
		else
			pillTrans = 1
			textColor = isSub and theme.TextSecondary or (self.IsGroupOnly and theme.TextPrimary or theme.TextSecondary)
			chevronColor = theme.TextMuted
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

		if self._chevronParts then
			for _, part in ipairs(self._chevronParts) do
				if animate then
					Spring.Tween(part, { BackgroundColor3 = chevronColor }, "Fast")
				else
					Spring.Stop(part)
					part.BackgroundColor3 = chevronColor
				end
			end
		end
	end

	self._refreshVisual = function(isHover, animate)
		refreshColors(self.Selected, isHover, animate)
	end

	if isGroupOnly or cfg.Expandable == true then
		self:_ensureChevron()
	end

	windowObj.Trove:Add(Themes.OnChanged(function()
		refreshColors(self.Selected, false, false)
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
		if #self.SubTabs > 0 then
			self:SetExpanded(not self.Expanded)
			-- Pure folder group or parent without sections only expands/collapses its subtabs
			if self.IsGroupOnly or self._sectionOrder == 0 then
				return
			end
		end
		windowObj:SelectTab(self)
	end)

	refreshColors(false, false, false)
	return self
end

function Tab:_ensureChevron()
	if self._chevronHolder then
		return self._chevronHolder
	end
	local theme = Themes.Get()
	local holder, parts = Icons.Chevron(self.NavButton, theme.TextMuted, 10, 15)
	holder.Name = "GroupChevron"
	holder.AnchorPoint = Vector2.new(1, 0.5)
	holder.Position = UDim2.new(1, -8, 0.5, 0)
	holder.Rotation = self.Expanded and 0 or -90
	self.TitleLabel.Size = UDim2.new(1, -30, 1, 0)
	self._chevronHolder = holder
	self._chevronParts = parts
	return holder
end

function Tab:_ensureSubContainer()
	if self._subBox then
		return self._subBox
	end
	local container = InstanceUtil.Create("Frame", {
		Name = "SubNavGroup_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = self.Expanded,
		LayoutOrder = self._baseOrder + 1,
		ZIndex = 12,
		Parent = self.Window.NavList,
	})

	local guide = InstanceUtil.Create("Frame", {
		Name = "TreeGuide",
		Position = UDim2.new(0, 14, 0, 2),
		Size = UDim2.new(0, 1, 1, -6),
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = container,
	})
	Themes.Bind(guide, { BackgroundColor3 = "Border" })

	local listHolder = InstanceUtil.Create("Frame", {
		Name = "SubListHolder",
		Position = UDim2.new(0, 20, 0, 2),
		Size = UDim2.new(1, -20, 1, -2),
		BackgroundTransparency = 1,
		ZIndex = 12,
		Parent = container,
	})
	InstanceUtil.AddListLayout(listHolder, 2, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)

	self._subBox = {
		Container = container,
		ListHolder = listHolder,
	}
	return self._subBox
end

function Tab:_nextSubOrder()
	self._subOrder += 1
	return self._subOrder
end

function Tab:_getSubTargetHeight()
	local n = #self.SubTabs
	if n == 0 then
		return 0
	end
	return n * 26 + math.max(0, n - 1) * 2 + 6
end

function Tab:SetExpanded(expanded, immediate)
	local targetExpanded = expanded == true
	self.Expanded = targetExpanded
	self._expandToken += 1
	local tok = self._expandToken

	if self._chevronHolder then
		local rot = targetExpanded and 0 or -90
		if immediate then
			Spring.Stop(self._chevronHolder)
			self._chevronHolder.Rotation = rot
		else
			Spring.Tween(self._chevronHolder, { Rotation = rot }, "Fast")
		end
	end

	if self._subBox then
		local container = self._subBox.Container
		local targetH = targetExpanded and self:_getSubTargetHeight() or 0
		if targetExpanded then
			container.Visible = true
		end
		if immediate then
			Spring.Stop(container)
			container.Size = UDim2.new(1, 0, 0, targetH)
			container.Visible = targetExpanded and (#self.SubTabs > 0)
		else
			Spring.Tween(container, { Size = UDim2.new(1, 0, 0, targetH) }, "Fast")
			if not targetExpanded then
				task.delay(0.24, function()
					if self._expandToken == tok and not self.Expanded and container.Parent then
						container.Visible = false
					end
				end)
			end
		end
	end
end

function Tab:AddSubTab(cfg)
	self:_ensureChevron()
	self:_ensureSubContainer()
	local subTab = Tab.New(self.Window, cfg, self)
	table.insert(self.SubTabs, subTab)
	table.insert(self.Window.Tabs, subTab)
	if self.Expanded then
		self:SetExpanded(true, true)
	end
	if not self.Window.ActiveTab then
		self.Window:SelectTab(subTab)
	end
	return subTab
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
