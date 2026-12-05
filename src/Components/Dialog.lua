--!nocheck
-- Components/Dialog.lua: 1:1 macOS Sonoma / Sequoia Modal Confirmation Sheet inside Window.MainFrame

local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")

local Dialog = {}
Dialog.__index = Dialog

local COLORS = {
	DestructiveDark = Color3.fromRGB(255, 69, 58),
	DestructiveLight = Color3.fromRGB(255, 59, 48),
	DestructiveHoverDark = Color3.fromRGB(255, 92, 82),
	DestructiveHoverLight = Color3.fromRGB(232, 46, 36),
	Warning = Color3.fromRGB(255, 159, 10),
	Success = Color3.fromRGB(48, 209, 88),
	AccentBlue = Color3.fromRGB(10, 132, 255),
	AccentBlueHover = Color3.fromRGB(40, 152, 255),
}

local function buildBadgeGlyph(badge, kind, baseColor)
	local z = 232
	if kind == "Success" then
		local shortArm = InstanceUtil.Create("Frame", {
			Name = "CheckShort",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, -5, 0.5, 2),
			Size = UDim2.new(0, 8, 0, 2.4),
			BackgroundColor3 = baseColor,
			BorderSizePixel = 0,
			Rotation = 45,
			ZIndex = z,
			Parent = badge,
		})
		InstanceUtil.AddCorner(shortArm, 2)

		local longArm = InstanceUtil.Create("Frame", {
			Name = "CheckLong",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 2, 0.5, -1),
			Size = UDim2.new(0, 14, 0, 2.4),
			BackgroundColor3 = baseColor,
			BorderSizePixel = 0,
			Rotation = -45,
			ZIndex = z,
			Parent = badge,
		})
		InstanceUtil.AddCorner(longArm, 2)
		return { shortArm, longArm }
	elseif kind == "Destructive" or kind == "Warning" then
		local stem = InstanceUtil.Create("Frame", {
			Name = "ExclaimStem",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 11),
			Size = UDim2.new(0, 2.6, 0, 13),
			BackgroundColor3 = baseColor,
			BorderSizePixel = 0,
			ZIndex = z,
			Parent = badge,
		})
		InstanceUtil.AddCorner(stem, 2)

		local dot = InstanceUtil.Create("Frame", {
			Name = "ExclaimDot",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 28),
			Size = UDim2.new(0, 3, 0, 3),
			BackgroundColor3 = baseColor,
			BorderSizePixel = 0,
			ZIndex = z,
			Parent = badge,
		})
		InstanceUtil.AddCorner(dot, 99)
		return { stem, dot }
	else
		local dot = InstanceUtil.Create("Frame", {
			Name = "InfoDot",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 11),
			Size = UDim2.new(0, 3, 0, 3),
			BackgroundColor3 = baseColor,
			BorderSizePixel = 0,
			ZIndex = z,
			Parent = badge,
		})
		InstanceUtil.AddCorner(dot, 99)

		local stem = InstanceUtil.Create("Frame", {
			Name = "InfoStem",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 18),
			Size = UDim2.new(0, 2.6, 0, 13),
			BackgroundColor3 = baseColor,
			BorderSizePixel = 0,
			ZIndex = z,
			Parent = badge,
		})
		InstanceUtil.AddCorner(stem, 2)
		return { dot, stem }
	end
end

local function normalizeButtons(cfg)
	if type(cfg.Buttons) == "table" and #cfg.Buttons > 0 then
		return cfg.Buttons
	end

	local list = {}
	if cfg.CancelText ~= false then
		table.insert(list, {
			Title = tostring(cfg.CancelText or "Cancel"),
			Style = "Secondary",
			IsCancel = true,
			Callback = cfg.OnCancel,
		})
	end

	local primaryStyle = cfg.Style
	if not primaryStyle then
		primaryStyle = (cfg.Destructive == true) and "Destructive" or "Primary"
	end

	table.insert(list, {
		Title = tostring(cfg.ConfirmText or cfg.PrimaryText or (primaryStyle == "Destructive" and "Delete" or "Confirm")),
		Style = primaryStyle,
		IsConfirm = true,
		Callback = cfg.OnConfirm or cfg.Callback,
	})
	return list
end

function Dialog.Show(window, cfg)
	if not (window and window.MainFrame and window.MainFrame.Parent) then
		return nil
	end
	cfg = cfg or {}

	if window.CloseDialog then
		window:CloseDialog(true)
	end
	if window.CloseActivePopover then
		window:CloseActivePopover()
	end

	local title = tostring(cfg.Title or "Confirm Action")
	local content = tostring(cfg.Content or cfg.Description or cfg.Message or "")
	local dismissOnBackdrop = cfg.DismissOnBackdrop == true
	local dismissOnEscape = cfg.DismissOnEscape ~= false

	local buttonsCfg = normalizeButtons(cfg)
	local hasDestructive = cfg.Destructive == true or cfg.Style == "Destructive"
	if not hasDestructive then
		for _, b in ipairs(buttonsCfg) do
			if b.Style == "Destructive" then
				hasDestructive = true
				break
			end
		end
	end

	local iconKind = cfg.Icon
	if iconKind == nil then
		iconKind = hasDestructive and "Destructive" or "Info"
	end

	local mainSize = window.MainFrame.AbsoluteSize
	local winW = math.max(mainSize.X, 520)
	local cardW = math.clamp(tonumber(cfg.Width) or 316, 260, winW - 48)
	local textAreaW = cardW - 44

	local titleBounds = TextService:GetTextSize(title, 15, Enum.Font.GothamBold, Vector2.new(textAreaW, 80))
	local titleH = math.clamp(math.ceil(titleBounds.Y), 20, 44)

	local bodyH = 0
	if content ~= "" then
		local bodyBounds = TextService:GetTextSize(content, 12, Enum.Font.Gotham, Vector2.new(textAreaW, 180))
		bodyH = math.clamp(math.ceil(bodyBounds.Y), 16, 128)
	end

	local stackedButtons = #buttonsCfg > 2 or cfg.StackButtons == true
	local btnH = 28
	local btnGap = 8
	local buttonsAreaH = stackedButtons and (#buttonsCfg * btnH + (#buttonsCfg - 1) * btnGap) or btnH

	-- Top padding (22) + Badge (42) + gap (12) + Title + (gap 6 + Body) + gap (18) + Buttons + bottom padding (20)
	local cardH = 22 + 42 + 12 + titleH + (bodyH > 0 and (6 + bodyH) or 0) + 18 + buttonsAreaH + 20

	-- Full-window Modal Scrim (clips to rounded CanvasGroup, blocks clicks underneath)
	local modalLayer = InstanceUtil.Create("TextButton", {
		Name = "ModalDialogLayer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = 220,
		Parent = window.MainFrame,
	})

	local scrim = InstanceUtil.Create("Frame", {
		Name = "BackdropScrim",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Themes.Get().IsLight and Color3.fromRGB(225, 228, 236) or Color3.fromRGB(6, 6, 8),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 221,
		Parent = modalLayer,
	})
	InstanceUtil.Create("UIGradient", {
		Rotation = 120,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(220, 224, 232)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 195, 206)),
		}),
		Parent = scrim,
	})

	local card = InstanceUtil.Create("Frame", {
		Name = "DialogSheet",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -14),
		Size = UDim2.new(0, cardW, 0, cardH),
		BorderSizePixel = 0,
		ZIndex = 225,
		Parent = modalLayer,
	})
	GlassSurface.Apply(card, {
		Role = "Popover",
		Radius = 14,
		SurfaceSheen = true,
	})
	GlassSurface.AddShadow(card, {
		Blur = 32,
		OffsetY = 10,
		Transparency = 0.42,
		LightTransparency = 0.66,
	})

	local cardScale = InstanceUtil.Create("UIScale", {
		Scale = 0.93,
		Parent = card,
	})

	-- Absorb clicks on card so backdrop tap handler doesn't trigger
	local cardBlocker = InstanceUtil.Create("TextButton", {
		Name = "CardBlocker",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 225,
		Parent = card,
	})
	cardBlocker.Active = true

	-- Top 42x42 macOS Icon Badge
	local badge = InstanceUtil.Create("Frame", {
		Name = "AlertIconBadge",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 22),
		Size = UDim2.new(0, 42, 0, 42),
		BorderSizePixel = 0,
		ZIndex = 230,
		Parent = card,
	})
	InstanceUtil.AddCorner(badge, 11)
	local badgeStroke = InstanceUtil.AddStroke(badge, Color3.new(1, 1, 1), 1, 0.72)

	local function resolveAccent(theme)
		if iconKind == "Destructive" then
			return theme.IsLight and COLORS.DestructiveLight or COLORS.DestructiveDark
		elseif iconKind == "Warning" then
			return COLORS.Warning
		elseif iconKind == "Success" then
			return COLORS.Success
		else
			return COLORS.AccentBlue
		end
	end

	local glyphParts = buildBadgeGlyph(badge, iconKind, resolveAccent(Themes.Get()))

	local yCursor = 22 + 42 + 12
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Name = "DialogTitle",
		Position = UDim2.new(0, 22, 0, yCursor),
		Size = UDim2.new(1, -44, 0, titleH),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextSize = 15,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 230,
		Parent = card,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })
	yCursor += titleH

	if bodyH > 0 then
		yCursor += 6
		local bodyLbl = InstanceUtil.Create("TextLabel", {
			Name = "DialogContent",
			Position = UDim2.new(0, 22, 0, yCursor),
			Size = UDim2.new(1, -44, 0, bodyH),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = content,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 230,
			Parent = card,
		})
		Themes.Bind(bodyLbl, { TextColor3 = "TextSecondary" })
		yCursor += bodyH
	end

	yCursor += 18
	local btnBar = InstanceUtil.Create("Frame", {
		Name = "ButtonsBar",
		Position = UDim2.new(0, 22, 0, yCursor),
		Size = UDim2.new(1, -44, 0, buttonsAreaH),
		BackgroundTransparency = 1,
		ZIndex = 230,
		Parent = card,
	})

	local closed = false
	local escConn = nil
	local themeConn = nil

	local function refreshColors()
		local theme = Themes.Get()
		scrim.BackgroundColor3 = theme.IsLight and Color3.fromRGB(220, 224, 232) or Color3.fromRGB(6, 6, 8)
		local accent = resolveAccent(theme)
		badge.BackgroundColor3 = accent
		badge.BackgroundTransparency = theme.IsLight and 0.86 or 0.82
		badgeStroke.Color = accent
		badgeStroke.Transparency = 0.62
		for _, p in ipairs(glyphParts) do
			p.BackgroundColor3 = accent
		end
	end

	local self = setmetatable({
		Instance = modalLayer,
		Card = card,
		Closed = false,
	}, Dialog)

	function self:Close(immediate)
		if closed then
			return
		end
		closed = true
		self.Closed = true
		if window._activeDialog == self then
			window._activeDialog = nil
		end
		if escConn then
			escConn:Disconnect()
			escConn = nil
		end
		if themeConn then
			themeConn:Disconnect()
			themeConn = nil
		end

		if immediate or not modalLayer.Parent then
			if modalLayer.Parent then
				modalLayer:Destroy()
			end
			return
		end

		Spring.Tween(scrim, { BackgroundTransparency = 1 }, "Fast")
		Spring.Tween(cardScale, { Scale = 0.94 }, "Fast")
		local out = Spring.Tween(card, { Position = UDim2.new(0.5, 0, 0.5, 10) }, "Fast")
		if out then
			out.Completed:Once(function()
				if modalLayer.Parent then
					modalLayer:Destroy()
				end
			end)
		else
			modalLayer:Destroy()
		end
	end

	local function findCancelCallback()
		for _, b in ipairs(buttonsCfg) do
			if b.IsCancel or b.Style == "Secondary" then
				return b.Callback
			end
		end
		return cfg.OnCancel
	end

	local barInnerW = cardW - 44
	local sideBtnW = (barInnerW - (btnGap * (#buttonsCfg - 1))) / math.max(#buttonsCfg, 1)

	for i, bCfg in ipairs(buttonsCfg) do
		local bStyle = bCfg.Style or "Secondary"
		local btn = InstanceUtil.Create("TextButton", {
			Name = "DialogBtn_" .. tostring(i),
			Position = stackedButtons
				and UDim2.new(0, 0, 0, (i - 1) * (btnH + btnGap))
				or UDim2.new(0, (i - 1) * (sideBtnW + btnGap), 0, 0),
			Size = stackedButtons
				and UDim2.new(1, 0, 0, btnH)
				or UDim2.new(0, sideBtnW, 0, btnH),
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = Enum.Font.GothamSemibold,
			Text = tostring(bCfg.Title or "OK"),
			TextSize = 12.5,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 232,
			Parent = btnBar,
		})
		Pointer.Bind(btn, "PointingHand")
		InstanceUtil.AddCorner(btn, 7)

		if bStyle == "Destructive" then
			Themes.Bind(btn, {
				BackgroundColor3 = function(t)
					return t.IsLight and COLORS.DestructiveLight or COLORS.DestructiveDark
				end,
				TextColor3 = function()
					return Color3.new(1, 1, 1)
				end,
			})
			btn.BackgroundTransparency = 0
		elseif bStyle == "Accent" or bStyle == "Primary" then
			Themes.Bind(btn, { BackgroundColor3 = "ToggleOnBg" })
			btn.TextColor3 = Color3.new(1, 1, 1)
			btn.BackgroundTransparency = 0
		else
			Themes.Bind(btn, {
				BackgroundColor3 = "ControlBg",
				BackgroundTransparency = "ControlTransparency",
				TextColor3 = "TextPrimary",
			})
			local st = InstanceUtil.AddStroke(btn, Color3.new(1, 1, 1), 1, 0.72)
			Themes.Bind(st, { Color = "Hairline" })
		end

		btn.MouseEnter:Connect(function()
			local theme = Themes.Get()
			if bStyle == "Destructive" then
				Spring.Tween(btn, {
					BackgroundColor3 = theme.IsLight and COLORS.DestructiveHoverLight or COLORS.DestructiveHoverDark,
				}, "Fast")
			elseif bStyle == "Accent" or bStyle == "Primary" then
				Spring.Tween(btn, { BackgroundColor3 = theme.ToggleOnBg:Lerp(Color3.new(1, 1, 1), 0.14) }, "Fast")
			elseif bStyle == "Secondary" then
				Spring.Tween(btn, { BackgroundColor3 = theme.ControlHover }, "Fast")
			else
				Spring.Tween(btn, { BackgroundTransparency = 0.14 }, "Fast")
			end
		end)

		btn.MouseLeave:Connect(function()
			local theme = Themes.Get()
			if bStyle == "Destructive" then
				Spring.Tween(btn, {
					BackgroundColor3 = theme.IsLight and COLORS.DestructiveLight or COLORS.DestructiveDark,
				}, "Fast")
			elseif bStyle == "Accent" or bStyle == "Primary" then
				Spring.Tween(btn, { BackgroundColor3 = theme.ToggleOnBg }, "Fast")
			elseif bStyle == "Secondary" then
				Spring.Tween(btn, { BackgroundColor3 = theme.ControlBg }, "Fast")
			else
				Spring.Tween(btn, { BackgroundTransparency = 0 }, "Fast")
			end
		end)

		btn.MouseButton1Click:Connect(function()
			if closed then
				return
			end
			self:Close(false)
			if type(bCfg.Callback) == "function" then
				task.spawn(bCfg.Callback)
			end
		end)
	end

	-- Backdrop tap: dismiss if allowed, or play subtle macOS attention pulse
	modalLayer.MouseButton1Click:Connect(function()
		if closed then
			return
		end
		if dismissOnBackdrop then
			self:Close(false)
			local onCancel = findCancelCallback()
			if type(onCancel) == "function" then
				task.spawn(onCancel)
			end
		else
			Spring.Tween(cardScale, { Scale = 1.02 }, "Fast")
			task.delay(0.09, function()
				if not closed and cardScale.Parent then
					Spring.Tween(cardScale, { Scale = 1 }, "Snappy")
				end
			end)
		end
	end)

	escConn = UserInputService.InputBegan:Connect(function(input, gpe)
		if not gpe and dismissOnEscape and input.KeyCode == Enum.KeyCode.Escape and not closed then
			self:Close(false)
			local onCancel = findCancelCallback()
			if type(onCancel) == "function" then
				task.spawn(onCancel)
			end
		end
	end)

	themeConn = Themes.OnChanged(refreshColors)
	modalLayer.Destroying:Connect(function()
		closed = true
		self.Closed = true
		if window._activeDialog == self then
			window._activeDialog = nil
		end
		if escConn then
			escConn:Disconnect()
			escConn = nil
		end
		if themeConn then
			themeConn:Disconnect()
			themeConn = nil
		end
	end)
	refreshColors()

	window._activeDialog = self

	-- Animate Sheet in
	local targetScrimTrans = Themes.Get().IsLight and 0.34 or 0.44
	Spring.Tween(scrim, { BackgroundTransparency = targetScrimTrans }, "Snappy")
	Spring.Tween(cardScale, { Scale = 1 }, "Bouncy")
	Spring.Tween(card, { Position = UDim2.new(0.5, 0, 0.5, 0) }, "Snappy")

	return self
end

return Dialog
