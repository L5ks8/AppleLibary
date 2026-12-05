--!nocheck
-- Components/Window.lua: macOS translucent split-view window with sidebar, avatar header, CTA footer & OverlayLayer

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local InstanceUtil = require("Utils/Instance")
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
	local reqW = cfg.Width or 820
	local reqH = cfg.Height or 520
	local winW = math.min(reqW, math.max(540, viewport.X - 60))
	local winH = math.min(reqH, math.max(380, viewport.Y - 80))

	local mainFrame = InstanceUtil.Create("Frame", {
		Name = "MainFrame",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, winW, 0, winH),
		ClipsDescendants = true,
		ZIndex = 10,
		Parent = screenGui,
	})
	GlassSurface.Apply(mainFrame, { Role = "Window", Radius = 18 })
	GlassSurface.SetBackdropBlurActive(true)

	-- Soft drop shadow aura behind the window
	local shadow = InstanceUtil.Create("Frame", {
		Name = "DropShadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 6),
		Size = UDim2.new(0, winW + 20, 0, winH + 20),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = screenGui,
	})
	InstanceUtil.AddCorner(shadow, 24)

	-- Left Sidebar (darker glass column matching the uploaded reference style)
	local sidebarW = cfg.SidebarWidth or 215
	local sidebar = InstanceUtil.Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarW, 1, 0),
		ZIndex = 11,
		Parent = mainFrame,
	})
	GlassSurface.Apply(sidebar, { Role = "Sidebar", Radius = 18, SpecularGradient = false })
	InstanceUtil.AddPadding(sidebar, 14, 14, 14, 14)

	-- Square off the inner right corner of sidebar via crisp 1px vertical hairline divider
	local vDivider = InstanceUtil.Create("Frame", {
		Name = "VerticalDivider",
		Position = UDim2.new(0, sidebarW, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 15,
		Parent = mainFrame,
	})
	Themes.Bind(vDivider, { BackgroundColor3 = "Hairline" })

	local topDotsBar = InstanceUtil.Create("Frame", {
		Name = "TrafficLightsBar",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = sidebar,
	})

	local titleBadge = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 56, 0, 0),
		Size = UDim2.new(1, -56, 1, 0),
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

	-- Player Avatar & Identity Header (inspired directly by reference screenshot)
	local profileBox = InstanceUtil.Create("Frame", {
		Name = "ProfileHeader",
		Position = UDim2.new(0, 0, 0, 28),
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		ZIndex = 12,
		Parent = sidebar,
	})

	local lp = Players.LocalPlayer
	local userId = lp and lp.UserId or 1
	local displayName = lp and lp.DisplayName or "Player"
	local userName = lp and lp.Name or "player"

	local avatarImg = InstanceUtil.Create("ImageLabel", {
		Size = UDim2.new(0, 40, 0, 40),
		Position = UDim2.new(0, 0, 0.5, -20),
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId),
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = profileBox,
	})
	InstanceUtil.AddCorner(avatarImg, 20)
	local avatarStroke = InstanceUtil.AddStroke(avatarImg, Color3.new(1, 1, 1), 1, 0.72)
	Themes.Bind(avatarImg, { BackgroundColor3 = "CardBg" })
	Themes.Bind(avatarStroke, { Color = "SpecularStroke" })

	local nameLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 50, 0, 4),
		Size = UDim2.new(1, -50, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = displayName,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 13,
		Parent = profileBox,
	})
	Themes.Bind(nameLbl, { TextColor3 = "TextPrimary" })

	local handleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 50, 0, 22),
		Size = UDim2.new(1, -50, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "@" .. userName,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 13,
		Parent = profileBox,
	})
	Themes.Bind(handleLbl, { TextColor3 = "TextMuted" })

	local profileDivider = InstanceUtil.Create("Frame", {
		Position = UDim2.new(0, 0, 0, 82),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = sidebar,
	})
	Themes.Bind(profileDivider, { BackgroundColor3 = "Hairline" })

	-- Scrollable Sidebar Tabs
	local navList = InstanceUtil.Create("ScrollingFrame", {
		Name = "TabNavigation",
		Position = UDim2.new(0, 0, 0, 92),
		Size = UDim2.new(1, 0, 1, -148),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageTransparency = 0.6,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 12,
		Parent = sidebar,
	})
	Themes.Bind(navList, { ScrollBarImageColor3 = "ScrollBar" })
	InstanceUtil.AddListLayout(navList, 4, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)

	-- Sidebar Footer (crisp white primary pill + compact "..." minimize square from reference screenshot)
	local footerRow = InstanceUtil.Create("Frame", {
		Name = "SidebarFooter",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		ZIndex = 13,
		Parent = sidebar,
	})

	local footerPrimaryBtn = InstanceUtil.Create("TextButton", {
		Name = "FooterPrimaryButton",
		Position = UDim2.new(0, 0, 0, 2),
		Size = UDim2.new(1, -46, 0, 36),
		Font = Enum.Font.GothamBold,
		Text = tostring(cfg.FooterButtonText or "Cycle Theme"),
		TextSize = 13,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 14,
		Parent = footerRow,
	})
	InstanceUtil.AddCorner(footerPrimaryBtn, 11)
	Themes.Bind(footerPrimaryBtn, {
		BackgroundColor3 = "PillPrimaryBg",
		TextColor3 = "PillPrimaryText",
	})

	local minimizeBtn = InstanceUtil.Create("TextButton", {
		Name = "FooterMinimizeBtn",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 2),
		Size = UDim2.new(0, 38, 0, 36),
		Font = Enum.Font.GothamBold,
		Text = "—",
		TextSize = 15,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 14,
		Parent = footerRow,
	})
	GlassSurface.Apply(minimizeBtn, { Role = "Control", Radius = 11, SpecularGradient = false })
	Themes.Bind(minimizeBtn, { TextColor3 = "TextPrimary" })

	-- Right Content Column
	local contentPanel = InstanceUtil.Create("Frame", {
		Name = "ContentPanel",
		Position = UDim2.new(0, sidebarW + 1, 0, 0),
		Size = UDim2.new(1, -(sidebarW + 1), 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = mainFrame,
	})
	InstanceUtil.AddPadding(contentPanel, 18, 22, 16, 22)

	-- Top Header inside Content Panel (Active section subtitle + Big Tab Title + Sub-line)
	local headerRegion = InstanceUtil.Create("Frame", {
		Name = "ContentHeader",
		Size = UDim2.new(1, 0, 0, 62),
		BackgroundTransparency = 1,
		ZIndex = 16,
		Parent = contentPanel,
	})

	local kickerLbl = InstanceUtil.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = tostring(cfg.Subtitle or "Active workspace"),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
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
		ZIndex = 16,
		Parent = headerRegion,
	})
	Themes.Bind(pageTitleLbl, { TextColor3 = "TextPrimary" })

	local pageSubLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 44),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = "Apple Liquid Glass UI Framework",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 16,
		Parent = headerRegion,
	})
	Themes.Bind(pageSubLbl, { TextColor3 = "Accent" })

	local contentRule = InstanceUtil.Create("Frame", {
		Position = UDim2.new(0, 0, 0, 68),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 16,
		Parent = contentPanel,
	})
	Themes.Bind(contentRule, { BackgroundColor3 = "Hairline" })

	local pageContainer = InstanceUtil.Create("Frame", {
		Name = "PageContainer",
		Position = UDim2.new(0, 0, 0, 78),
		Size = UDim2.new(1, 0, 1, -78),
		BackgroundTransparency = 1,
		ZIndex = 17,
		Parent = contentPanel,
	})

	-- Floating Glass Restore Pill (when minimized)
	local restorePill = InstanceUtil.Create("TextButton", {
		Name = "RestorePill",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 18),
		Size = UDim2.new(0, 190, 0, 36),
		Font = Enum.Font.GothamBold,
		Text = "✦ " .. tostring(cfg.Title or "Apple Glass UI"),
		TextSize = 13,
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 600,
		Parent = screenGui,
	})
	GlassSurface.Apply(restorePill, { Role = "Popover", Radius = 18 })
	Themes.Bind(restorePill, { TextColor3 = "TextPrimary" })

	local self = setmetatable({
		Library = lib,
		Trove = trove,
		ScreenGui = screenGui,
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
		_baseSize = UDim2.new(0, winW, 0, winH),
	}, Window)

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
			Content = "Current theme: " .. Themes.GetCurrentName(),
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

	-- Smooth Window Dragging (respects WindowDragLocked so Sliders never drag window)
	local dragging = false
	local dragStart = nil
	local startPos = nil

	local function attachDrag(dragSurface)
		trove:Connect(dragSurface.InputBegan, function(input)
			if self.WindowDragLocked then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = mainFrame.Position
			end
		end)
	end

	attachDrag(topDotsBar)
	attachDrag(headerRegion)

	trove:Connect(UserInputService.InputChanged, function(input)
		if dragging and not self.WindowDragLocked and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			local nextPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			mainFrame.Position = nextPos
			shadow.Position = UDim2.new(nextPos.X.Scale, nextPos.X.Offset, nextPos.Y.Scale, nextPos.Y.Offset + 6)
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

function Window:AddTab(cfg)
	local tab = Tab.New(self, cfg)
	table.insert(self.Tabs, tab)
	if not self.ActiveTab then
		self:SelectTab(tab)
	end
	return tab
end

function Window:SelectTab(targetTab)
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
	self.Minimized = true
	GlassSurface.SetBackdropBlurActive(false)
	Spring.Tween(self.MainFrame, { Size = UDim2.new(0, self._baseSize.X.Offset, 0, 0) }, "Snappy")
	Spring.Tween(self.Shadow, { BackgroundTransparency = 1 }, "Snappy")
	task.delay(0.18, function()
		if self.Minimized and self.MainFrame.Parent then
			self.MainFrame.Visible = false
			self.Shadow.Visible = false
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
	self.MainFrame.Visible = true
	self.Shadow.Visible = true
	GlassSurface.SetBackdropBlurActive(true)
	Spring.Tween(self.MainFrame, { Size = self._baseSize }, "Bouncy")
	Spring.Tween(self.Shadow, { BackgroundTransparency = 0.72 }, "Snappy")
end

function Window:Destroy()
	GlassSurface.DestroyBackdropBlur()
	self.Trove:Destroy()
end

return Window
