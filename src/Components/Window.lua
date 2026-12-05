--!nocheck
-- Components/Window.lua: macOS 26 Tahoe floating inset Liquid Glass split-view window

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")
local Trove = require("Core/Trove")
local Runtime = require("Core/Runtime")
local Notification = require("Components/Notification")
local Tab = require("Components/Tab")

local Window = {}
Window.__index = Window

local function resolveGuiParent()
	if type(gethui) == "function" then
		local ok, gui = pcall(gethui)
		if ok and typeof(gui) == "Instance" then
			return gui
		end
	end
	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and typeof(coreGui) == "Instance" then
		return coreGui
	end
	local lp = Players.LocalPlayer
	return lp and lp:FindFirstChildOfClass("PlayerGui")
end

local function makeTrafficDot(parent, color, xOffset, onClick)
	local dot = InstanceUtil.Create("TextButton", {
		Size = UDim2.new(0, 12, 0, 12),
		Position = UDim2.new(0, xOffset, 0.5, -6),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 16,
		Parent = parent,
	})
	InstanceUtil.AddCorner(dot, 6)
	if onClick then
		dot.MouseButton1Click:Connect(onClick)
	end
	return dot
end

function Window.New(lib, cfg)
	cfg = cfg or {}
	local trove = Trove.new()
	local parentGui = resolveGuiParent()

	local screenGui = InstanceUtil.Create("ScreenGui", {
		Name = cfg.Name or "AppleGlassUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		DisplayOrder = cfg.DisplayOrder or 200,
		Parent = parentGui,
	})
	trove:Add(screenGui)
	Runtime.RegisterUI(screenGui)

	local overlayLayer = InstanceUtil.Create("Frame", {
		Name = "OverlayLayer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 500,
		Parent = screenGui,
	})

	Notification.Init(overlayLayer, trove)

	local viewport = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
	local reqW = cfg.Width or 860
	local reqH = cfg.Height or 540
	local winW = math.min(reqW, math.max(580, viewport.X - 60))
	local winH = math.min(reqH, math.max(400, viewport.Y - 80))

	-- WindowRoot holds both layered shadows and clipped MainFrame + UIScale for clean Minimize/Drag
	local windowRoot = InstanceUtil.Create("Frame", {
		Name = "WindowRoot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, winW, 0, winH),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = screenGui,
	})

	local rootScale = InstanceUtil.Create("UIScale", {
		Scale = 1,
		Parent = windowRoot,
	})

	local shadow = GlassSurface.AddShadow(windowRoot, 22, 5)

	local mainFrame = InstanceUtil.Create("Frame", {
		Name = "MainFrame",
		Size = UDim2.new(1, 0, 1, 0),
		ClipsDescendants = true,
		ZIndex = 10,
		Parent = windowRoot,
	})
	GlassSurface.Apply(mainFrame, { Role = "Window", Radius = 22 })
	GlassSurface.SetBackdropBlurActive(true)

	-- Floating Inset Liquid Glass Sidebar (macOS 26 Tahoe style: 10px margin -> 14px concentric radius)
	local sidebarW = cfg.SidebarWidth or 224
	local sidebar = InstanceUtil.Create("Frame", {
		Name = "Sidebar",
		Position = UDim2.new(0, 10, 0, 10),
		Size = UDim2.new(0, sidebarW, 1, -20),
		ClipsDescendants = true,
		ZIndex = 11,
		Parent = mainFrame,
	})
	GlassSurface.Apply(sidebar, { Role = "Sidebar", Radius = 14 })
	InstanceUtil.AddPadding(sidebar, 12, 12, 12, 12)

	local topDotsBar = InstanceUtil.Create("Frame", {
		Name = "TrafficLightsBar",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = sidebar,
	})

	local titleBadge = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 58, 0, 0),
		Size = UDim2.new(1, -58, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = tostring(cfg.Title or "APPLE GLASS"),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 15,
		Parent = topDotsBar,
	})
	Themes.Bind(titleBadge, { TextColor3 = "TextMuted" })

	-- Player Avatar & Identity Header
	local profileBox = InstanceUtil.Create("Frame", {
		Name = "ProfileHeader",
		Position = UDim2.new(0, 0, 0, 26),
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		ZIndex = 12,
		Parent = sidebar,
	})

	local lp = Players.LocalPlayer
	local userId = lp and lp.UserId or 1
	local displayName = lp and lp.DisplayName or "Player"
	local userName = lp and lp.Name or "player"

	local avatarImg = InstanceUtil.Create("ImageLabel", {
		Size = UDim2.new(0, 36, 0, 36),
		Position = UDim2.new(0, 0, 0.5, -18),
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId),
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = profileBox,
	})
	InstanceUtil.AddCorner(avatarImg, 18)
	local avatarStroke = InstanceUtil.AddStroke(avatarImg, Color3.new(1, 1, 1), 1, 0.72)
	Themes.Bind(avatarImg, { BackgroundColor3 = "CardBg" })
	Themes.Bind(avatarStroke, { Color = "SpecularStroke" })

	local nameLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 46, 0, 3),
		Size = UDim2.new(1, -46, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = displayName,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 13,
		Parent = profileBox,
	})
	Themes.Bind(nameLbl, { TextColor3 = "TextPrimary" })

	local handleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 46, 0, 21),
		Size = UDim2.new(1, -46, 0, 15),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "@" .. userName,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 13,
		Parent = profileBox,
	})
	Themes.Bind(handleLbl, { TextColor3 = "TextMuted" })

	-- Apple Pill Sidebar Tab Searchbar (iOS 26 style)
	local tabSearchWrap = InstanceUtil.Create("Frame", {
		Name = "SidebarSearch",
		Position = UDim2.new(0, 0, 0, 76),
		Size = UDim2.new(1, 0, 0, 32),
		ZIndex = 13,
		Parent = sidebar,
	})
	GlassSurface.Apply(tabSearchWrap, { Role = "Control", Radius = 999, SpecularGradient = false })

	local searchIcon, searchParts = Icons.Search(tabSearchWrap, Themes.Get().TextMuted, 13, 14)
	searchIcon.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Position = UDim2.new(0, 11, 0.5, 0)

	local tabSearchBox = InstanceUtil.Create("TextBox", {
		Name = "TabSearchBox",
		Position = UDim2.new(0, 30, 0, 0),
		Size = UDim2.new(1, -40, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		PlaceholderText = "Search tabs...",
		Text = "",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 14,
		Parent = tabSearchWrap,
	})
	Themes.Bind(tabSearchBox, {
		TextColor3 = "TextPrimary",
		PlaceholderColor3 = "TextMuted",
	})

	-- Scrollable Sidebar Tabs (explicit CanvasSize sync)
	local navList = InstanceUtil.Create("ScrollingFrame", {
		Name = "TabNavigation",
		Position = UDim2.new(0, 0, 0, 116),
		Size = UDim2.new(1, 0, 1, -160),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageTransparency = 0.6,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ZIndex = 12,
		Parent = sidebar,
	})
	Themes.Bind(navList, { ScrollBarImageColor3 = "ScrollBar" })
	local navLayout = InstanceUtil.AddListLayout(navList, 4, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)
	trove:Connect(navLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		navList.CanvasSize = UDim2.new(0, 0, 0, navLayout.AbsoluteContentSize.Y + 8)
	end)

	-- Sidebar Footer (crisp iOS 26 capsule primary pill + circular/rounded Minimize icon button)
	local footerRow = InstanceUtil.Create("Frame", {
		Name = "SidebarFooter",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		ZIndex = 13,
		Parent = sidebar,
	})

	local footerPrimaryBtn = InstanceUtil.Create("TextButton", {
		Name = "FooterPrimaryButton",
		Position = UDim2.new(0, 0, 0, 1),
		Size = UDim2.new(1, -42, 0, 34),
		Font = Enum.Font.GothamBold,
		Text = tostring(cfg.FooterButtonText or "Cycle Theme"),
		TextSize = 12,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 14,
		Parent = footerRow,
	})
	InstanceUtil.AddCorner(footerPrimaryBtn, 999)
	Themes.Bind(footerPrimaryBtn, {
		BackgroundColor3 = "PillPrimaryBg",
		TextColor3 = "PillPrimaryText",
	})

	local minimizeBtn = InstanceUtil.Create("TextButton", {
		Name = "FooterMinimizeBtn",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.new(0, 34, 0, 34),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 14,
		Parent = footerRow,
	})
	GlassSurface.Apply(minimizeBtn, { Role = "Control", Radius = 999, SpecularGradient = false })
	local minIcon, minParts = Icons.Minus(minimizeBtn, Themes.Get().TextPrimary, 13, 15)
	minIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	minIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

	-- Right Content Column (starts after floating sidebar inset + 12px gutter)
	local contentLeft = 10 + sidebarW + 12
	local contentPanel = InstanceUtil.Create("Frame", {
		Name = "ContentPanel",
		Position = UDim2.new(0, contentLeft, 0, 10),
		Size = UDim2.new(1, -(contentLeft + 10), 1, -20),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = mainFrame,
	})

	-- Top Header inside Content Panel
	local headerRegion = InstanceUtil.Create("Frame", {
		Name = "ContentHeader",
		Position = UDim2.new(0, 6, 0, 4),
		Size = UDim2.new(1, -16, 0, 62),
		BackgroundTransparency = 1,
		ZIndex = 16,
		Parent = contentPanel,
	})

	local kickerLbl = InstanceUtil.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = tostring(cfg.Subtitle or "Active workspace"),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 16,
		Parent = headerRegion,
	})
	Themes.Bind(kickerLbl, { TextColor3 = "TextMuted" })

	local pageTitleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 17),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "Overview",
		TextSize = 21,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 16,
		Parent = headerRegion,
	})
	Themes.Bind(pageTitleLbl, { TextColor3 = "TextPrimary" })

	local pageSubLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 44),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = "MacBook Frosted Glass UI",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 16,
		Parent = headerRegion,
	})
	Themes.Bind(pageSubLbl, { TextColor3 = "TextSecondary" })

	local contentRule = InstanceUtil.Create("Frame", {
		Position = UDim2.new(0, 6, 0, 69),
		Size = UDim2.new(1, -16, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 16,
		Parent = contentPanel,
	})
	Themes.Bind(contentRule, { BackgroundColor3 = "Hairline" })

	local pageContainer = InstanceUtil.Create("Frame", {
		Name = "PageContainer",
		Position = UDim2.new(0, 0, 0, 76),
		Size = UDim2.new(1, 0, 1, -76),
		BackgroundTransparency = 1,
		ZIndex = 17,
		Parent = contentPanel,
	})

	-- Floating Glass Restore Pill (when minimized, zero tofu glyphs)
	local restorePill = InstanceUtil.Create("TextButton", {
		Name = "RestorePill",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 18),
		Size = UDim2.new(0, 184, 0, 36),
		Font = Enum.Font.GothamBold,
		Text = tostring(cfg.Title or "Apple Glass UI"),
		TextSize = 13,
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 600,
		Parent = screenGui,
	})
	GlassSurface.Apply(restorePill, { Role = "Popover", Radius = 999 })
	Themes.Bind(restorePill, { TextColor3 = "TextPrimary" })

	local self = setmetatable({
		Library = lib,
		Trove = trove,
		ScreenGui = screenGui,
		WindowRoot = windowRoot,
		RootScale = rootScale,
		MainFrame = mainFrame,
		Shadow = shadow,
		OverlayLayer = overlayLayer,
		NavList = navList,
		PageContainer = pageContainer,
		PageTitleLabel = pageTitleLbl,
		PageSubLabel = pageSubLbl,
		RestorePill = restorePill,
		Tabs = {},
		ActiveTab = nil,
		Minimized = false,
		WindowDragLocked = false,
		_tabOrder = 0,
		_activePopoverCloser = nil,
	}, Window)

	trove:Add(Themes.OnChanged(function(theme)
		Icons.SetColor(searchParts, theme.TextMuted)
		Icons.SetColor(minParts, theme.TextPrimary)
	end))

	trove:Connect(tabSearchBox:GetPropertyChangedSignal("Text"), function()
		local q = string.lower(tabSearchBox.Text)
		for _, t in ipairs(self.Tabs) do
			t.NavButton.Visible = (q == "") or (string.find(string.lower(t.Title), q, 1, true) ~= nil)
		end
	end)

	-- Traffic lights actions
	makeTrafficDot(topDotsBar, Color3.fromRGB(255, 95, 86), 0, function()
		self:Destroy()
	end)
	makeTrafficDot(topDotsBar, Color3.fromRGB(255, 189, 46), 18, function()
		self:Minimize()
	end)
	makeTrafficDot(topDotsBar, Color3.fromRGB(39, 201, 63), 36, function()
		lib:Notify({
			Title = cfg.Title or "Apple Glass UI",
			Content = "Active theme: " .. Themes.GetCurrentName(),
			Duration = 3,
			Type = "Info",
		})
	end)

	trove:Connect(minimizeBtn.MouseButton1Click, function()
		self:Minimize()
	end)

	trove:Connect(restorePill.MouseButton1Click, function()
		self:Restore()
	end)

	trove:Connect(footerPrimaryBtn.MouseButton1Click, function()
		if type(cfg.OnFooterClick) == "function" then
			cfg.OnFooterClick(self)
		else
			local names = Themes.GetThemeNames()
			local current = Themes.GetCurrentName()
			local nextIdx = 1
			for i, n in ipairs(names) do
				if n == current then
					nextIdx = (i % #names) + 1
					break
				end
			end
			self:SetTheme(names[nextIdx])
			lib:Notify({
				Title = "Theme Switched",
				Content = "Active preset: " .. names[nextIdx],
				Duration = 2.5,
				Type = "Success",
			})
		end
	end)

	-- Smooth Window Dragging (moves WindowRoot so MainFrame & Shadow stay aligned)
	local dragging = false
	local dragStart = nil
	local startPos = nil

	local function attachDrag(dragSurface)
		trove:Connect(dragSurface.InputBegan, function(input)
			if self.WindowDragLocked then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				self:CloseActivePopover()
				dragging = true
				dragStart = input.Position
				startPos = windowRoot.Position
			end
		end)
	end

	attachDrag(topDotsBar)
	attachDrag(headerRegion)

	trove:Connect(UserInputService.InputChanged, function(input)
		if dragging and not self.WindowDragLocked and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			windowRoot.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	trove:Connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	-- Toggle keybind (RightControl by default)
	local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightControl
	trove:Connect(UserInputService.InputBegan, function(input, gpe)
		if not gpe and input.KeyCode == toggleKey then
			if self.Minimized then
				self:Restore()
			else
				self:Minimize()
			end
		end
	end)

	return self
end

function Window:_nextTabOrder()
	self._tabOrder += 1
	return self._tabOrder
end

function Window:CloseActivePopover()
	if type(self._activePopoverCloser) == "function" then
		local closer = self._activePopoverCloser
		self._activePopoverCloser = nil
		pcall(closer)
	end
end

function Window:SetActivePopover(closerFn)
	if self._activePopoverCloser and self._activePopoverCloser ~= closerFn then
		self:CloseActivePopover()
	end
	self._activePopoverCloser = closerFn
end

function Window:AddTab(cfg)
	local tab = Tab.New(self, cfg)
	table.insert(self.Tabs, tab)
	if not self.ActiveTab then
		self:SelectTab(tab)
	end
	return tab
end

function Window:SelectTab(targetTab)
	self:CloseActivePopover()
	for _, t in ipairs(self.Tabs) do
		t:SetSelected(t == targetTab)
	end
	self.ActiveTab = targetTab
	if targetTab then
		self.PageTitleLabel.Text = targetTab.Title
		self.PageSubLabel.Text = targetTab.Subtitle
	end
end

function Window:SetTheme(themeName)
	return Themes.SetTheme(themeName)
end

function Window:Minimize()
	if self.Minimized then
		return
	end
	self:CloseActivePopover()
	self.Minimized = true
	GlassSurface.SetBackdropBlurActive(false)
	Spring.Tween(self.RootScale, { Scale = 0.92 }, "Fast")
	task.delay(0.14, function()
		if self.Minimized and self.WindowRoot.Parent then
			self.WindowRoot.Visible = false
			self.RestorePill.Visible = true
		end
	end)
end

function Window:Restore()
	if not self.Minimized then
		return
	end
	self.Minimized = false
	self.RestorePill.Visible = false
	self.RootScale.Scale = 0.94
	self.WindowRoot.Visible = true
	GlassSurface.SetBackdropBlurActive(true)
	Spring.Tween(self.RootScale, { Scale = 1 }, "Bouncy")
end

function Window:Destroy()
	self:CloseActivePopover()
	GlassSurface.DestroyBackdropBlur()
	self.Trove:Destroy()
end

return Window
