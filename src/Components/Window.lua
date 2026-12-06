--!nocheck
-- Components/Window.lua: 1:1 macOS Sonoma / Sequoia System Settings Chrome (flush 215px sidebar, 52px unified titlebar)

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Pointer = require("Utils/Pointer")
local SearchUtil = require("Utils/Search")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")
local Trove = require("Core/Trove")
local Runtime = require("Core/Runtime")
local Notification = require("Components/Notification")
local Dialog = require("Components/Dialog")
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
		Position = UDim2.new(0, xOffset, 0, 18),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 16,
		Parent = parent,
	})
	InstanceUtil.AddCorner(dot, 6)
	InstanceUtil.AddStroke(dot, Color3.new(0, 0, 0), 1, 0.86)
	if onClick then
		dot.MouseButton1Click:Connect(onClick)
	end
	Pointer.Bind(dot, "PointingHand")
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
	Pointer.SetLightMode(Themes.Get().IsLight)
	Pointer.Init(screenGui, trove)

	local overlayLayer = InstanceUtil.Create("Frame", {
		Name = "OverlayLayer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 500,
		Parent = screenGui,
	})

	Notification.Init(overlayLayer, trove)

	-- Dim + vignette behind the window (below WindowRoot ZIndex 4), fades with the world blur
	GlassSurface.CreateBackdrop(screenGui, 1)

	local viewport = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
	local reqW = cfg.Width or 740
	local reqH = cfg.Height or 500
	local winW = math.min(reqW, math.max(540, viewport.X - 60))
	local winH = math.min(reqH, math.max(380, viewport.Y - 80))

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

	local WINDOW_RADIUS = 12
	InstanceUtil.AddCorner(windowRoot, WINDOW_RADIUS)
	local shadow = GlassSurface.AddShadow(windowRoot, WINDOW_RADIUS, 5)

	-- CanvasGroup instead of Frame+ClipsDescendants: ClipsDescendants ignores UICorner, so the flush
	-- sidebar used to poke out as square corners. A CanvasGroup clips every child to the rounded
	-- shape and gives us GroupTransparency for the minimize/restore fade.
	local mainFrame = InstanceUtil.Create("CanvasGroup", {
		Name = "MainFrame",
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		GroupTransparency = 0,
		ZIndex = 10,
		Parent = windowRoot,
	})
	InstanceUtil.AddCorner(mainFrame, WINDOW_RADIUS)
	-- The group itself stays clear: sidebar and content pane each carry their own translucent fill,
	-- so the sidebar is not stacked on top of the window fill (stacking made it ~99% opaque and
	-- hid the blur completely).
	mainFrame.BackgroundTransparency = 1

	-- Specular rim lives INSIDE the group (1px inset, concentric radius) so it is clipped round and
	-- fades together with the window. A Border stroke on the group itself would be clipped away.
	local rimFrame = InstanceUtil.Create("Frame", {
		Name = "SpecularRim",
		Position = UDim2.new(0, 1, 0, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundTransparency = 1,
		ZIndex = 40,
		Parent = mainFrame,
	})
	InstanceUtil.AddCorner(rimFrame, WINDOW_RADIUS - 1)
	local outerStroke = InstanceUtil.AddStroke(rimFrame, Color3.new(1, 1, 1), 1, 0.84)
	Themes.Bind(outerStroke, {
		Color = "SpecularStroke",
		Transparency = "SpecularTransparency",
	})
	GlassSurface.SetBackdropBlurActive(true)

	-- Flush Left 215px Translucent Sidebar (zero floating margin, zero footer button clutter)
	local sidebarW = cfg.SidebarWidth or 215
	local sidebar = InstanceUtil.Create("Frame", {
		Name = "Sidebar",
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(0, sidebarW, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 11,
		Parent = mainFrame,
	})
	Themes.Bind(sidebar, {
		BackgroundColor3 = "SidebarBg",
		BackgroundTransparency = function(theme)
			return GlassSurface.WindowSurfaceTransparency(theme, "SidebarTransparency")
		end,
	})

	local vDivider = InstanceUtil.Create("Frame", {
		Name = "VerticalDivider",
		Position = UDim2.new(0, sidebarW, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 16,
		Parent = mainFrame,
	})
	Themes.Bind(vDivider, { BackgroundColor3 = "Hairline" })

	local contentBg = InstanceUtil.Create("Frame", {
		Name = "ContentBg",
		Position = UDim2.new(0, sidebarW, 0, 0),
		Size = UDim2.new(1, -sidebarW, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = mainFrame,
	})
	Themes.Bind(contentBg, {
		BackgroundColor3 = "WindowBg",
		BackgroundTransparency = function(theme)
			return GlassSurface.WindowSurfaceTransparency(theme, "WindowTransparency")
		end,
	})

	local topDotsBar = InstanceUtil.Create("Frame", {
		Name = "TrafficLightsBar",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = sidebar,
	})

	-- Native macOS Search Field (28px H, 6px Radius)
	local searchWrap = InstanceUtil.Create("Frame", {
		Name = "SidebarSearch",
		Position = UDim2.new(0, 10, 0, 50),
		Size = UDim2.new(1, -20, 0, 28),
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = sidebar,
	})
	InstanceUtil.AddCorner(searchWrap, 6)
	Themes.Bind(searchWrap, {
		BackgroundColor3 = "SearchBg",
		BackgroundTransparency = "SearchTrans",
	})
	local searchStroke = InstanceUtil.AddStroke(searchWrap, Color3.new(1, 1, 1), 1, 0.88)
	Themes.Bind(searchStroke, { Color = "Hairline" })

	local searchIcon, searchParts = Icons.Search(searchWrap, Themes.Get().TextMuted, 12, 14)
	searchIcon.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Position = UDim2.new(0, 9, 0.5, 0)

	local tabSearchBox = InstanceUtil.Create("TextBox", {
		Name = "TabSearchBox",
		Position = UDim2.new(0, 27, 0, 0),
		Size = UDim2.new(1, -54, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		PlaceholderText = "Search",
		Text = "",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClearTextOnFocus = false,
		ZIndex = 14,
		Parent = searchWrap,
	})
	Pointer.Bind(tabSearchBox, "IBeam")
	Themes.Bind(tabSearchBox, {
		TextColor3 = "TextPrimary",
		PlaceholderColor3 = "TextMuted",
	})

	local clearSearchBtn = InstanceUtil.Create("TextButton", {
		Name = "ClearSearchBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -5, 0.5, 0),
		Size = UDim2.new(0, 18, 0, 18),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 15,
		Parent = searchWrap,
	})
	Pointer.Bind(clearSearchBtn, "Disappearing")
	local clearIcon, clearParts = Icons.Close(clearSearchBtn, Themes.Get().TextMuted, 9, 16)
	clearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	clearIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

	-- Clean Apple Account Row (44px H, zero border/box)
	local profileBox = InstanceUtil.Create("Frame", {
		Name = "ProfileHeader",
		Position = UDim2.new(0, 10, 0, 88),
		Size = UDim2.new(1, -20, 0, 44),
		BackgroundTransparency = 1,
		ZIndex = 12,
		Parent = sidebar,
	})

	local lp = Players.LocalPlayer
	local userId = lp and lp.UserId or 1
	local displayName = lp and lp.DisplayName or "Player"
	local userName = lp and lp.Name or "player"

	local avatarImg = InstanceUtil.Create("ImageLabel", {
		Size = UDim2.new(0, 32, 0, 32),
		Position = UDim2.new(0, 4, 0.5, -16),
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId),
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = profileBox,
	})
	InstanceUtil.AddCorner(avatarImg, 16)
	Themes.Bind(avatarImg, { BackgroundColor3 = "CardBg" })

	local nameLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 44, 0, 6),
		Size = UDim2.new(1, -46, 0, 16),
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
		Position = UDim2.new(0, 44, 0, 22),
		Size = UDim2.new(1, -46, 0, 14),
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

	-- Scrollable Sidebar Tabs (28px rows, flush to bottom with clean padding)
	local navList = InstanceUtil.Create("ScrollingFrame", {
		Name = "TabNavigation",
		Position = UDim2.new(0, 0, 0, 140),
		Size = UDim2.new(1, 0, 1, -148),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageTransparency = 0.65,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ZIndex = 12,
		Parent = sidebar,
	})
	Themes.Bind(navList, { ScrollBarImageColor3 = "ScrollBar" })
	InstanceUtil.AddPadding(navList, 0, 10, 10, 10)
	local navLayout = InstanceUtil.AddListLayout(navList, 2, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)
	trove:Connect(navLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		navList.CanvasSize = UDim2.new(0, 0, 0, navLayout.AbsoluteContentSize.Y + 12)
	end)

	-- Global Search Results Panel (replaces profile + tab nav while search query is active)
	local searchResultsPanel = InstanceUtil.Create("Frame", {
		Name = "SearchResultsPanel",
		Position = UDim2.new(0, 0, 0, 86),
		Size = UDim2.new(1, 0, 1, -94),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 13,
		Parent = sidebar,
	})

	local searchResultsHeader = InstanceUtil.Create("TextLabel", {
		Name = "SearchResultsHeader",
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -24, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = "Search Results (0)",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 14,
		Parent = searchResultsPanel,
	})
	Themes.Bind(searchResultsHeader, { TextColor3 = "TextSecondary" })

	local resultsList = InstanceUtil.Create("ScrollingFrame", {
		Name = "SearchResultsList",
		Position = UDim2.new(0, 0, 0, 22),
		Size = UDim2.new(1, 0, 1, -22),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageTransparency = 0.55,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 14,
		Parent = searchResultsPanel,
	})
	Themes.Bind(resultsList, { ScrollBarImageColor3 = "ScrollBar" })
	InstanceUtil.AddPadding(resultsList, 4, 8, 10, 8)
	local resultsLayout = InstanceUtil.AddListLayout(resultsList, 4, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)
	trove:Connect(resultsLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		resultsList.CanvasSize = UDim2.new(0, 0, 0, resultsLayout.AbsoluteContentSize.Y + 14)
	end)

	-- Right Content Column
	local contentPanel = InstanceUtil.Create("Frame", {
		Name = "ContentPanel",
		Position = UDim2.new(0, sidebarW + 1, 0, 0),
		Size = UDim2.new(1, -(sidebarW + 1), 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = mainFrame,
	})

	-- Unified 52px macOS Titlebar with Back/Forward chevrons + 15px Bold Page Title + 1px bottom hairline
	local titlebar = InstanceUtil.Create("Frame", {
		Name = "Titlebar",
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		ZIndex = 16,
		Parent = contentPanel,
	})

	local backBtn = InstanceUtil.Create("TextButton", {
		Name = "BackButton",
		Position = UDim2.new(0, 14, 0.5, -12),
		Size = UDim2.new(0, 24, 0, 24),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 17,
		Parent = titlebar,
	})
	Pointer.Bind(backBtn, "PointingHand")
	InstanceUtil.AddCorner(backBtn, 6)
	local backIcon, backParts = Icons.ChevronLeft(backBtn, Themes.Get().TextMuted, 11, 18)
	backIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	backIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

	local fwdBtn = InstanceUtil.Create("TextButton", {
		Name = "ForwardButton",
		Position = UDim2.new(0, 40, 0.5, -12),
		Size = UDim2.new(0, 24, 0, 24),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 17,
		Parent = titlebar,
	})
	Pointer.Bind(fwdBtn, "PointingHand")
	InstanceUtil.AddCorner(fwdBtn, 6)
	local fwdIcon, fwdParts = Icons.ArrowRight(fwdBtn, Themes.Get().TextMuted, 11, 18)
	fwdIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	fwdIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

	local pageTitleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 74, 0, 0),
		Size = UDim2.new(1, -92, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "Settings",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 17,
		Parent = titlebar,
	})
	Themes.Bind(pageTitleLbl, { TextColor3 = "TextPrimary" })

	local titlebarRule = InstanceUtil.Create("Frame", {
		Position = UDim2.new(0, 0, 0, 52),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		ZIndex = 16,
		Parent = contentPanel,
	})
	Themes.Bind(titlebarRule, { BackgroundColor3 = "Hairline" })

	local pageContainer = InstanceUtil.Create("Frame", {
		Name = "PageContainer",
		Position = UDim2.new(0, 0, 0, 53),
		Size = UDim2.new(1, 0, 1, -53),
		BackgroundTransparency = 1,
		ZIndex = 17,
		Parent = contentPanel,
	})

	-- Clean Floating Restore Pill when minimized (macOS mini titlebar pill)
	local pillTitle = tostring(cfg.Title or "System Settings")
	local pillBounds = TextService:GetTextSize(pillTitle, 12, Enum.Font.GothamSemibold, Vector2.new(260, 34))
	local pillW = math.clamp(math.ceil(pillBounds.X) + 64, 148, 240)

	local restorePill = InstanceUtil.Create("TextButton", {
		Name = "RestorePill",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.new(0, pillW, 0, 34),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 600,
		Parent = screenGui,
	})
	InstanceUtil.AddCorner(restorePill, 17)
	GlassSurface.AddShadow(restorePill, {
		Radius = 17,
		Blur = 18,
		OffsetY = 4,
		Transparency = 0.56,
		LightTransparency = 0.80,
	}, 599)
	Themes.Bind(restorePill, {
		BackgroundColor3 = "PopoverBg",
		BackgroundTransparency = "PopoverTransparency",
	})
	local pillStroke = InstanceUtil.AddStroke(restorePill, Color3.new(1, 1, 1), 1, 0.55)
	Themes.Bind(pillStroke, { Color = "Hairline" })
	local pillScale = InstanceUtil.Create("UIScale", { Scale = 1, Parent = restorePill })

	local miniDotColors = {
		Color3.fromRGB(255, 95, 87),
		Color3.fromRGB(254, 188, 46),
		Color3.fromRGB(40, 200, 64),
	}
	for idx, dotColor in ipairs(miniDotColors) do
		local miniDot = InstanceUtil.Create("Frame", {
			Name = "MiniDot_" .. tostring(idx),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14 + (idx - 1) * 10, 0.5, 0),
			Size = UDim2.new(0, 6, 0, 6),
			BackgroundColor3 = dotColor,
			BorderSizePixel = 0,
			ZIndex = 602,
			Parent = restorePill,
		})
		InstanceUtil.AddCorner(miniDot, 3)
	end

	local pillLabel = InstanceUtil.Create("TextLabel", {
		Name = "PillLabel",
		Position = UDim2.new(0, 48, 0, 0),
		Size = UDim2.new(1, -60, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = pillTitle,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 602,
		Parent = restorePill,
	})
	Themes.Bind(pillLabel, { TextColor3 = "TextPrimary" })

	local wheelActionName = "AppleGlassUI_WheelLock"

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
		ResultsList = resultsList,
		PageContainer = pageContainer,
		PageTitleLabel = pageTitleLbl,
		RestorePill = restorePill,
		PillScale = pillScale,
		Tabs = {},
		ActiveTab = nil,
		Minimized = false,
		WindowDragLocked = false,
		_scrollLocks = {},
		_wheelLockBound = false,
		_wheelActionName = wheelActionName,
		_animToken = 0,
		_animating = false,
		_restorePos = nil,
		_shadowRest = nil,
		_tabOrder = 0,
		_activePopoverCloser = nil,
		_activeDialog = nil,
		_history = {},
		_historyIdx = 0,
		_navigatingHistory = false,
		_searchIndex = {},
		_flagTargets = {},
		_highlightToken = 0,
		_activeHighlight = nil,
		_refreshSearch = nil,
	}, Window)

	if Notification.BindWindow then
		Notification.BindWindow(self)
	end

	local function refreshHistoryButtons()
		local t = Themes.Get()
		local canBack = self._historyIdx > 1
		local canFwd = self._historyIdx < #self._history
		Icons.SetColor(backParts, canBack and t.TextPrimary or t.TextMuted)
		Icons.SetColor(fwdParts, canFwd and t.TextPrimary or t.TextMuted)
		for _, p in ipairs(backParts) do
			p.BackgroundTransparency = canBack and 0.1 or 0.65
		end
		for _, p in ipairs(fwdParts) do
			p.BackgroundTransparency = canFwd and 0.1 or 0.65
		end
	end
	self._refreshHistory = refreshHistoryButtons

	local function buildSearchResults()
		for _, child in ipairs(resultsList:GetChildren()) do
			if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
				child:Destroy()
			end
		end

		local query = SearchUtil.Trim(tabSearchBox.Text)
		if query == "" then
			clearSearchBtn.Visible = false
			searchResultsPanel.Visible = false
			profileBox.Visible = true
			navList.Visible = true
			return
		end

		clearSearchBtn.Visible = true
		searchResultsPanel.Visible = true
		profileBox.Visible = false
		navList.Visible = false

		local matches = {}
		for idx, entry in ipairs(self._searchIndex) do
			if entry.Row and entry.Row.Parent then
				local tabTitle = entry.Tab and entry.Tab.Title or ""
				local secTitle = entry.Section and entry.Section.Title or ""
				local score = SearchUtil.Score(query, entry.Title, entry.Description, tabTitle, secTitle)
				if score > 0 then
					table.insert(matches, {
						Score = score,
						Order = idx,
						Entry = entry,
					})
				end
			end
		end

		table.sort(matches, function(a, b)
			if a.Score ~= b.Score then
				return a.Score > b.Score
			end
			return a.Order < b.Order
		end)

		searchResultsHeader.Text = string.format("Search Results (%d)", #matches)
		resultsList.CanvasPosition = Vector2.new(0, 0)

		local theme = Themes.Get()
		if #matches == 0 then
			local emptyLbl = InstanceUtil.Create("TextLabel", {
				Name = "EmptyResults",
				Size = UDim2.new(1, 0, 0, 36),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = "No matching settings",
				TextSize = 11.5,
				TextColor3 = theme.TextMuted,
				TextXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = 1,
				ZIndex = 15,
				Parent = resultsList,
			})
			local _ = emptyLbl
			return
		end

		local hlHex, strokeHex, strokeThick
		if theme.IsLight then
			hlHex = "#0A0A0C"
			strokeHex = "#C2C2CC"
			strokeThick = "0.9"
		else
			hlHex = "#FFFFFF"
			strokeHex = "#787884"
			strokeThick = "0.9"
		end

		local cardW = sidebarW - 16
		local titleW = math.max(90, cardW - 62)
		local descW = math.max(100, cardW - 34)

		for i, item in ipairs(matches) do
			local entry = item.Entry
			local titleStr = tostring(entry.Title or "")
			local descStr = tostring(entry.Description or "")
			local hasDesc = descStr ~= ""

			local tBounds = TextService:GetTextSize(titleStr, 12, Enum.Font.GothamBold, Vector2.new(titleW, 60))
			local titleH = math.clamp(math.ceil(tBounds.Y) + 1, 15, 32)
			local descH = 0
			if hasDesc then
				local dBounds = TextService:GetTextSize(descStr, 11, Enum.Font.Gotham, Vector2.new(descW, 48))
				descH = math.clamp(math.ceil(dBounds.Y) + 1, 14, 28)
			end

			local footerY = 8 + titleH + (hasDesc and (3 + descH) or 0) + 4
			local cardH = footerY + 14 + 8

			local cardBtn = InstanceUtil.Create("TextButton", {
				Name = "SearchResult_" .. tostring(i),
				Size = UDim2.new(1, 0, 0, cardH),
				BackgroundColor3 = theme.CardHover,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = i,
				ZIndex = 15,
				Parent = resultsList,
			})
			InstanceUtil.AddCorner(cardBtn, 6)

			local dotOuter = InstanceUtil.Create("Frame", {
				Name = "BulletOuter",
				Position = UDim2.new(0, 6, 0, 9),
				Size = UDim2.new(0, 14, 0, 14),
				BackgroundColor3 = theme.ControlBg,
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				ZIndex = 16,
				Parent = cardBtn,
			})
			InstanceUtil.AddCorner(dotOuter, 7)

			local dotInner = InstanceUtil.Create("Frame", {
				Name = "BulletInner",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, 5, 0, 5),
				BackgroundColor3 = theme.TextPrimary,
				BorderSizePixel = 0,
				ZIndex = 17,
				Parent = dotOuter,
			})
			InstanceUtil.AddCorner(dotInner, 3)

			InstanceUtil.Create("TextLabel", {
				Name = "ScoreLabel",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -6, 0, 8),
				Size = UDim2.new(0, 32, 0, 15),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = tostring(item.Score) .. "%",
				TextSize = 10,
				TextColor3 = theme.TextMuted,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 16,
				Parent = cardBtn,
			})

			InstanceUtil.Create("TextLabel", {
				Name = "TitleLabel",
				Position = UDim2.new(0, 26, 0, 8),
				Size = UDim2.new(1, -62, 0, titleH),
				BackgroundTransparency = 1,
				RichText = true,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Font = Enum.Font.GothamBold,
				Text = SearchUtil.HighlightRichText(titleStr, query, hlHex, strokeHex, strokeThick),
				TextSize = 12,
				TextColor3 = theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = 16,
				Parent = cardBtn,
			})

			if hasDesc then
				InstanceUtil.Create("TextLabel", {
					Name = "DescLabel",
					Position = UDim2.new(0, 26, 0, 8 + titleH + 3),
					Size = UDim2.new(1, -34, 0, descH),
					BackgroundTransparency = 1,
					RichText = true,
					TextWrapped = true,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Font = Enum.Font.Gotham,
					Text = SearchUtil.HighlightRichText(descStr, query, hlHex, strokeHex, strokeThick),
					TextSize = 11,
					TextColor3 = theme.TextSecondary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ZIndex = 16,
					Parent = cardBtn,
				})
			end

			InstanceUtil.Create("TextLabel", {
				Name = "CategoryLabel",
				Position = UDim2.new(0, 26, 0, footerY),
				Size = UDim2.new(1, -34, 0, 14),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = entry.Tab and entry.Tab.Title or "",
				TextSize = 10.5,
				TextColor3 = theme.TextMuted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 16,
				Parent = cardBtn,
			})

			cardBtn.MouseEnter:Connect(function()
				Spring.Tween(cardBtn, { BackgroundTransparency = 0.55 }, "Fast")
			end)
			cardBtn.MouseLeave:Connect(function()
				Spring.Tween(cardBtn, { BackgroundTransparency = 1 }, "Fast")
			end)
			cardBtn.MouseButton1Click:Connect(function()
				self:NavigateToSearchItem(entry)
			end)
			Pointer.Bind(cardBtn, "PointingHand")
		end
	end
	self._refreshSearch = buildSearchResults

	trove:Add(Themes.OnChanged(function(theme)
		Pointer.SetLightMode(theme.IsLight)
		Icons.SetColor(searchParts, theme.TextMuted)
		Icons.SetColor(clearParts, theme.TextMuted)
		refreshHistoryButtons()
		if SearchUtil.Trim(tabSearchBox.Text) ~= "" then
			buildSearchResults()
		end
	end))

	trove:Connect(backBtn.MouseButton1Click, function()
		if self._historyIdx > 1 then
			self._historyIdx -= 1
			self._navigatingHistory = true
			self:SelectTab(self._history[self._historyIdx])
			self._navigatingHistory = false
			refreshHistoryButtons()
		end
	end)

	trove:Connect(fwdBtn.MouseButton1Click, function()
		if self._historyIdx < #self._history then
			self._historyIdx += 1
			self._navigatingHistory = true
			self:SelectTab(self._history[self._historyIdx])
			self._navigatingHistory = false
			refreshHistoryButtons()
		end
	end)

	trove:Connect(tabSearchBox.Focused, function()
		local t = Themes.Get()
		Spring.Tween(searchStroke, { Color = t.TextSecondary, Transparency = 0.25 }, "Fast")
	end)

	trove:Connect(tabSearchBox.FocusLost, function()
		local t = Themes.Get()
		Spring.Tween(searchStroke, { Color = t.Hairline, Transparency = 0.88 }, "Fast")
	end)

	trove:Connect(clearSearchBtn.MouseButton1Click, function()
		tabSearchBox.Text = ""
	end)

	trove:Connect(tabSearchBox:GetPropertyChangedSignal("Text"), buildSearchResults)

	-- Classic macOS Traffic Lights: Red=Close, Amber=Minimize, Green=Cycle Monochrome Theme
	makeTrafficDot(topDotsBar, Color3.fromRGB(255, 95, 87), 18, function()
		self:Destroy()
	end)
	makeTrafficDot(topDotsBar, Color3.fromRGB(254, 188, 46), 38, function()
		self:Minimize()
	end)
	makeTrafficDot(topDotsBar, Color3.fromRGB(40, 200, 64), 58, function()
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
			Title = "Appearance",
			Content = "Theme: " .. names[nextIdx],
			Duration = 2,
		})
	end)

	trove:Connect(restorePill.MouseEnter, function()
		Spring.Tween(pillScale, { Scale = 1.04 }, "Fast")
		Spring.Tween(restorePill, { BackgroundColor3 = Themes.Get().CardHover }, "Fast")
	end)
	trove:Connect(restorePill.MouseLeave, function()
		Spring.Tween(pillScale, { Scale = 1.0 }, "Fast")
		Spring.Tween(restorePill, { BackgroundColor3 = Themes.Get().PopoverBg }, "Fast")
	end)
	trove:Connect(restorePill.MouseButton1Click, function()
		self:Restore()
	end)
	Pointer.Bind(restorePill, "PointingHand")
	Pointer.RegisterSurface(windowRoot, {
		IsActive = function()
			return not self.Minimized
		end,
	})
	Pointer.RegisterSurface(restorePill, {
		IsActive = function()
			return self.Minimized
		end,
	})

	-- Smooth Window Dragging via TrafficLightsBar or Right Titlebar
	local dragging = false
	local dragStart = nil
	local startPos = nil

	local function attachDrag(dragSurface)
		Pointer.Bind(dragSurface, function()
			return dragging and "ClosedHand" or "OpenHand"
		end)
		trove:Connect(dragSurface.InputBegan, function(input)
			if self.WindowDragLocked or self._animating or self.Minimized then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				self:CloseActivePopover()
				dragging = true
				Pointer.SetDrag("WindowDrag", "ClosedHand")
				dragStart = input.Position
				startPos = windowRoot.Position
			end
		end)
	end

	attachDrag(topDotsBar)
	attachDrag(titlebar)

	trove:Connect(UserInputService.InputChanged, function(input)
		if dragging and not self.WindowDragLocked and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			windowRoot.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	trove:Connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging then
				dragging = false
				Pointer.SetDrag("WindowDrag", nil)
			end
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

	trove:Add(function()
		if self._wheelLockBound then
			self._wheelLockBound = false
			pcall(function()
				ContextActionService:UnbindAction(self._wheelActionName)
			end)
		end
	end)
	screenGui.Destroying:Connect(function()
		trove:Clean()
	end)

	refreshHistoryButtons()
	return self
end

function Window:_nextTabOrder()
	self._tabOrder += 1
	return self._tabOrder
end

function Window:_syncScrollLockState()
	local locked = next(self._scrollLocks) ~= nil
	if self.NavList and self.NavList.Parent then
		self.NavList.ScrollingEnabled = not locked
	end
	if self.ResultsList and self.ResultsList.Parent then
		self.ResultsList.ScrollingEnabled = not locked
	end
	for _, tab in ipairs(self.Tabs) do
		if tab.Page and tab.Page.Parent then
			tab.Page.ScrollingEnabled = not locked
		end
	end
	if locked and not self._wheelLockBound then
		self._wheelLockBound = true
		pcall(function()
			ContextActionService:BindActionAtPriority(
				self._wheelActionName,
				function()
					return Enum.ContextActionResult.Sink
				end,
				false,
				Enum.ContextActionPriority.High.Value + 5000,
				Enum.UserInputType.MouseWheel
			)
		end)
	elseif not locked and self._wheelLockBound then
		self._wheelLockBound = false
		pcall(function()
			ContextActionService:UnbindAction(self._wheelActionName)
		end)
	end
end

function Window:PushScrollLock(key)
	if not key then return end
	self._scrollLocks[key] = true
	self:_syncScrollLockState()
end

function Window:PopScrollLock(key)
	if not key then return end
	self._scrollLocks[key] = nil
	self:_syncScrollLockState()
end

function Window:CloseActivePopover()
	if type(self._activePopoverCloser) == "function" then
		local closer = self._activePopoverCloser
		self._activePopoverCloser = nil
		pcall(closer)
	end
	self:PopScrollLock("ActivePopover")
end

function Window:SetActivePopover(closerFn)
	if self._activePopoverCloser and self._activePopoverCloser ~= closerFn then
		self:CloseActivePopover()
	end
	self._activePopoverCloser = closerFn
	if closerFn then
		self:PushScrollLock("ActivePopover")
	else
		self:PopScrollLock("ActivePopover")
	end
end

function Window:Dialog(cfg)
	return Dialog.Show(self, cfg)
end

function Window:CloseDialog(immediate)
	if self._activeDialog then
		local dlg = self._activeDialog
		self._activeDialog = nil
		dlg:Close(immediate)
	end
end

function Window:AddTab(cfg)
	local tab = Tab.New(self, cfg)
	table.insert(self.Tabs, tab)
	if not self.ActiveTab and not tab.IsGroupOnly then
		self:SelectTab(tab)
	end
	return tab
end

function Window:AddGroup(cfg)
	local groupCfg = {}
	if type(cfg) == "table" then
		for k, v in pairs(cfg) do
			groupCfg[k] = v
		end
	elseif type(cfg) == "string" then
		groupCfg.Title = cfg
	end
	groupCfg.IsGroup = true
	return self:AddTab(groupCfg)
end

function Window:SelectTab(targetTab)
	if targetTab and targetTab.IsGroupOnly then
		targetTab:SetExpanded(not targetTab.Expanded)
		return
	end
	if targetTab and targetTab.ParentTab and not targetTab.ParentTab.Expanded then
		targetTab.ParentTab:SetExpanded(true)
	end
	self:CloseActivePopover()
	for _, t in ipairs(self.Tabs) do
		t:SetSelected(t == targetTab)
	end
	if targetTab and not self._navigatingHistory and targetTab ~= self.ActiveTab then
		while #self._history > self._historyIdx do
			table.remove(self._history)
		end
		table.insert(self._history, targetTab)
		self._historyIdx = #self._history
	end
	self.ActiveTab = targetTab
	if targetTab then
		self.PageTitleLabel.Text = targetTab.ParentTab
			and (targetTab.ParentTab.Title .. "  ›  " .. targetTab.Title)
			or targetTab.Title
	end
	if self._refreshHistory then
		self._refreshHistory()
	end
end

function Window:RegisterSearchItem(entry)
	if type(entry) ~= "table" or not entry.Title or not entry.Row then
		return
	end
	table.insert(self._searchIndex, entry)
	if self._refreshSearch and self.ScreenGui and self.ScreenGui.Parent then
		local searchBox = self.ScreenGui:FindFirstChild("TabSearchBox", true)
		if searchBox and SearchUtil.Trim(searchBox.Text) ~= "" then
			task.defer(self._refreshSearch)
		end
	end
end

function Window:NavigateToSearchItem(entry)
	if not entry or not entry.Tab or not entry.Row or not entry.Row.Parent then
		return
	end

	self:SelectTab(entry.Tab)
	if entry.Tab._syncCanvas then
		entry.Tab:_syncCanvas()
	end

	local row = entry.Row
	local page = entry.Tab.Page

	self._highlightToken += 1
	local token = self._highlightToken
	if self._activeHighlight and self._activeHighlight.Parent then
		self._activeHighlight:Destroy()
		self._activeHighlight = nil
	end

	-- Calculate padding offsets so the highlight spans cleanly across the whole grouped row
	local pad = row:FindFirstChildOfClass("UIPadding")
	local padL = pad and pad.PaddingLeft.Offset or 0
	local padR = pad and pad.PaddingRight.Offset or 0
	local padT = pad and pad.PaddingTop.Offset or 0
	local padB = pad and pad.PaddingBottom.Offset or 0

	local theme = Themes.Get()
	local hlFill, hlStrokeColor
	if theme.IsLight then
		hlFill = Color3.fromRGB(24, 24, 28)
		hlStrokeColor = Color3.fromRGB(90, 90, 98)
	else
		hlFill = Color3.fromRGB(235, 235, 242)
		hlStrokeColor = Color3.fromRGB(190, 190, 200)
	end

	local hl = InstanceUtil.Create("Frame", {
		Name = "SearchRowHighlight",
		Position = UDim2.new(0, -padL + 3, 0, -padT + 2),
		Size = UDim2.new(1, padL + padR - 6, 1, padT + padB - 4),
		BackgroundColor3 = hlFill,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = row.ZIndex,
		Parent = row,
	})
	InstanceUtil.AddCorner(hl, 7)
	local hlStroke = InstanceUtil.AddStroke(hl, hlStrokeColor, 1.5, 1)
	self._activeHighlight = hl

	local scrollInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local fadeInInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local pulseInfo = TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local fadeOutInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	Spring.Tween(hl, { BackgroundTransparency = 0.80 }, fadeInInfo)
	Spring.Tween(hlStroke, { Transparency = 0.15 }, fadeInInfo)

	task.spawn(function()
		-- Yield a frame after Visible=true so AbsolutePosition reflects the newly visible ScrollingFrame
		task.wait()
		if token ~= self._highlightToken or not row.Parent or not page.Parent then
			return
		end
		if entry.Tab._syncCanvas then
			entry.Tab:_syncCanvas()
		end
		local relY = (row.AbsolutePosition.Y - page.AbsolutePosition.Y) + page.CanvasPosition.Y
		local maxScroll = math.max(0, page.CanvasSize.Y.Offset - page.AbsoluteSize.Y)
		local targetY = math.clamp(relY - math.floor(math.max(0, page.AbsoluteSize.Y - row.AbsoluteSize.Y) * 0.35), 0, maxScroll)
		Spring.Tween(page, { CanvasPosition = Vector2.new(0, targetY) }, scrollInfo)

		task.wait(0.26)
		if token ~= self._highlightToken or not hl.Parent then
			return
		end
		Spring.Tween(hl, { BackgroundTransparency = 0.72 }, pulseInfo)
		Spring.Tween(hlStroke, { Transparency = 0.05 }, pulseInfo)

		task.wait(0.24)
		if token ~= self._highlightToken or not hl.Parent then
			return
		end
		Spring.Tween(hl, { BackgroundTransparency = 0.82 }, pulseInfo)
		Spring.Tween(hlStroke, { Transparency = 0.20 }, pulseInfo)

		task.wait(1.30)
		if token ~= self._highlightToken or not hl.Parent then
			return
		end
		Spring.Tween(hl, { BackgroundTransparency = 1 }, fadeOutInfo)
		local outTween = Spring.Tween(hlStroke, { Transparency = 1 }, fadeOutInfo)
		if outTween then
			outTween.Completed:Once(function()
				if hl.Parent and token == self._highlightToken then
					hl:Destroy()
					self._activeHighlight = nil
				end
			end)
		elseif hl.Parent then
			hl:Destroy()
			self._activeHighlight = nil
		end
	end)
end

function Window:RegisterOptionTarget(flag, entry)
	if flag and type(entry) == "table" then
		self._flagTargets[tostring(flag)] = entry
	end
end

-- Navigate to a Tab object, Tab title string, Flag name, Row Instance, or search entry and highlight it
function Window:NavigateTo(target)
	if not target then
		return false
	end
	if self.Minimized then
		self:Restore()
	end

	-- Direct Tab object
	if type(target) == "table" and target.Page and target.NavButton then
		self:SelectTab(target)
		return true
	end

	-- Search entry table { Tab, Row, ... }
	if type(target) == "table" and target.Tab and target.Row then
		self:NavigateToSearchItem(target)
		return true
	end

	-- Target descriptor { Flag = ..., Tab = ..., Target = ..., Title = ... }
	if type(target) == "table" then
		local inner = target.Flag or target.Target or target.Title or target.Tab
		if inner then
			return self:NavigateTo(inner)
		end
		return false
	end

	local key = tostring(target)

	-- 1. Registered Flag lookup
	local flagEntry = self._flagTargets[key]
	if flagEntry and flagEntry.Tab then
		if flagEntry.Row and flagEntry.Row.Parent then
			self:NavigateToSearchItem(flagEntry)
		else
			self:SelectTab(flagEntry.Tab)
		end
		return true
	end

	-- 2. Exact Row Instance match
	if typeof(target) == "Instance" then
		for _, entry in ipairs(self._searchIndex) do
			if entry.Row == target then
				self:NavigateToSearchItem(entry)
				return true
			end
		end
	end

	-- 3. Exact or case-insensitive Tab title match
	local lowerKey = string.lower(key)
	for _, tab in ipairs(self.Tabs) do
		if tab.Title == key or string.lower(tab.Title) == lowerKey then
			self:SelectTab(tab)
			return true
		end
	end

	-- 4. Search index Title / Description / Section match
	local exactMatch, partialMatch = nil, nil
	for _, entry in ipairs(self._searchIndex) do
		local tLower = string.lower(entry.Title or "")
		if entry.Row and entry.Row.Parent then
			if tLower == lowerKey then
				exactMatch = entry
				break
			elseif not partialMatch and (string.find(tLower, lowerKey, 1, true) or string.find(string.lower(entry.Description or ""), lowerKey, 1, true)) then
				partialMatch = entry
			end
		end
	end
	if exactMatch or partialMatch then
		self:NavigateToSearchItem(exactMatch or partialMatch)
		return true
	end

	return false
end

function Window:Notify(cfg)
	cfg = type(cfg) == "table" and table.clone(cfg) or {}
	cfg.Window = self
	return Notification.Notify(cfg)
end

function Window:LiveActivity(cfg)
	cfg = type(cfg) == "table" and table.clone(cfg) or {}
	cfg.Window = self
	return Notification.LiveActivity(cfg)
end

function Window:Snippet(cfg)
	cfg = type(cfg) == "table" and table.clone(cfg) or {}
	cfg.Window = self
	return Notification.Snippet(cfg)
end

-- Check whether a required setting/flag is enabled; if not, show an actionable Snippet notification
-- with Enable + Go-to-Settings buttons that toggle the control or navigate straight to its row.
function Window:RequireSetting(cfg)
	cfg = cfg or {}
	local flag = cfg.Flag
	local opt = flag and self.Library and self.Library.Options and self.Library.Options[flag] or nil
	local targetEntry = flag and self._flagTargets[tostring(flag)] or nil

	local isMet = false
	if type(cfg.Check) == "function" then
		isMet = cfg.Check(opt) == true
	elseif opt ~= nil then
		if opt.Enabled ~= nil then
			isMet = opt.Enabled == true
		elseif type(opt.Value) == "boolean" then
			isMet = opt.Value == true
		elseif type(opt.Value) == "string" then
			isMet = opt.Value ~= ""
		elseif type(opt.Value) == "number" then
			isMet = opt.Value > 0
		else
			isMet = opt.Value ~= nil
		end
	end

	if isMet then
		return true, nil
	end

	local humanTitle = targetEntry and targetEntry.Title
	if targetEntry and targetEntry.Row and (not humanTitle or humanTitle == tostring(flag)) then
		for _, entry in ipairs(self._searchIndex) do
			if entry.Row == targetEntry.Row and entry.Title and entry.Title ~= "" then
				humanTitle = entry.Title
				break
			end
		end
	end
	local settingName = cfg.SettingTitle or humanTitle or tostring(flag or "Setting")
	local tabName = (targetEntry and targetEntry.Tab and targetEntry.Tab.Title) or cfg.Tab or "Settings"
	local title = cfg.Title or (settingName .. " Required")
	local content = cfg.Content or string.format("Enable %s in %s before continuing.", settingName, tabName)

	local buttons = {}
	if cfg.AllowEnable ~= false and opt then
		table.insert(buttons, {
			Title = cfg.EnableText or "Enable Now",
			Style = "Primary",
			Navigate = cfg.NavigateOnEnable and (cfg.Navigate or flag) or nil,
			KeepOpen = cfg.KeepOpenOnEnable == true,
			Callback = function(notif)
				if type(opt.SetEnabled) == "function" then
					opt:SetEnabled(true)
				elseif type(opt.SetValue) == "function" then
					opt:SetValue(true)
				end
				if cfg.KeepOpenOnEnable then
					notif:Update({
						Icon = "Check",
						Duration = 2.2,
						Buttons = {
							{
								Title = cfg.DoneText or "Done",
								Style = "Default",
							},
						},
					})
				end
				if type(cfg.OnEnabled) == "function" then
					task.spawn(cfg.OnEnabled, opt, notif)
				end
			end,
		})
	end

	table.insert(buttons, {
		Title = cfg.NavigateText or ("Open " .. tabName),
		Style = (cfg.AllowEnable == false or not opt) and "Primary" or "Default",
		Navigate = cfg.Navigate or flag or tabName,
		Callback = cfg.OnNavigate,
	})

	local handle = self:Snippet({
		Id = cfg.Id or ("Require_" .. tostring(flag or settingName)),
		Title = title,
		Subtitle = cfg.Subtitle or tabName,
		Content = content,
		Icon = cfg.Icon or "Warning",
		Duration = cfg.Duration ~= nil and cfg.Duration or 8,
		Buttons = buttons,
	})

	return false, handle
end

function Window:SetTheme(themeName)
	return Themes.SetTheme(themeName)
end

function Window:SetPointersEnabled(enabled)
	Pointer.SetEnabled(enabled)
end

-- Shadow fade helpers (UIShadow uses Transparency, 9-slice fallback uses ImageTransparency)
local function shadowProp(shadow)
	if shadow and shadow:IsA("ImageLabel") then
		return "ImageTransparency"
	end
	return "Transparency"
end

-- Where the window collapses to: centre of the restore pill, in WindowRoot (AnchorPoint 0.5) space
local function pillTargetPosition(self)
	local pill = self.RestorePill
	return UDim2.new(pill.Position.X.Scale, pill.Position.X.Offset, pill.Position.Y.Scale, pill.Position.Y.Offset + pill.Size.Y.Offset / 2)
end

local MINIMIZED_SCALE = 0.22

function Window:Minimize()
	if self.Minimized then
		return
	end
	self:CloseActivePopover()
	self.Minimized = true
	self._animating = true
	self._animToken += 1
	local token = self._animToken

	if not self._restorePos then
		self._restorePos = self.WindowRoot.Position
	end
	if self.Shadow and self._shadowRest == nil then
		local ok, v = pcall(function()
			return self.Shadow[shadowProp(self.Shadow)]
		end)
		self._shadowRest = ok and v or nil
	end

	GlassSurface.SetBackdropBlurActive(false)
	Spring.Tween(self.RootScale, { Scale = MINIMIZED_SCALE }, "WindowMinimize")
	Spring.Tween(self.MainFrame, { GroupTransparency = 1 }, "WindowMinimize")
	if self.Shadow then
		Spring.Tween(self.Shadow, { [shadowProp(self.Shadow)] = 1 }, "WindowMinimize")
	end
	local moveTween = Spring.Tween(self.WindowRoot, { Position = pillTargetPosition(self) }, "WindowMinimize")

	local function finish()
		if token ~= self._animToken or not self.Minimized or not self.WindowRoot.Parent then
			return
		end
		self._animating = false
		self.WindowRoot.Visible = false
		self.PillScale.Scale = 0.6
		self.RestorePill.Visible = true
		Spring.Tween(self.PillScale, { Scale = 1 }, "PillPop")
	end
	if moveTween then
		moveTween.Completed:Once(finish)
	else
		finish()
	end
end

function Window:Restore()
	if not self.Minimized then
		return
	end
	self.Minimized = false
	self._animating = true
	self._animToken += 1
	local token = self._animToken

	self.RestorePill.Visible = false
	if not self.WindowRoot.Visible then
		-- Start fully collapsed at the pill so the window grows out of it
		self.RootScale.Scale = MINIMIZED_SCALE
		self.MainFrame.GroupTransparency = 1
		self.WindowRoot.Position = pillTargetPosition(self)
		self.WindowRoot.Visible = true
	end

	GlassSurface.SetBackdropBlurActive(true)
	Spring.Tween(self.RootScale, { Scale = 1 }, "WindowRestore")
	Spring.Tween(self.MainFrame, { GroupTransparency = 0 }, "WindowRestore")
	if self.Shadow then
		local restShadow = Themes.Get().IsLight and 0.78 or 0.56
		Spring.Tween(self.Shadow, { [shadowProp(self.Shadow)] = restShadow }, "WindowRestore")
	end
	local target = self._restorePos or UDim2.new(0.5, 0, 0.5, 0)
	local moveTween = Spring.Tween(self.WindowRoot, { Position = target }, "WindowRestore")

	local function finish()
		if token ~= self._animToken or self.Minimized then
			return
		end
		self._animating = false
		self._restorePos = nil
		self._shadowRest = nil
	end
	if moveTween then
		moveTween.Completed:Once(finish)
	else
		finish()
	end
end

function Window:Toggle()
	if self.Minimized then
		self:Restore()
	else
		self:Minimize()
	end
end

function Window:Destroy()
	self:CloseDialog(true)
	self:CloseActivePopover()
	GlassSurface.DestroyBackdropBlur()
	self.Trove:Destroy()
end

return Window
