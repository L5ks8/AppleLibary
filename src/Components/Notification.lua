--!nocheck
-- Components/Notification.lua: Apple HIG Notifications, Live Activities & Interactive Snippets for macOS

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")

local Notification = {}

Notification.ProgressStyle = "None"
Notification.MaxVisible = 5

local WIDTH = 356
local EDGE = 18
local GAP = 10
local RADIUS = 16

local MOTION = {
	SlideIn = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Pop = TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	SlideOut = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
	Resize = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Collapse = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
}

local TONE_COLORS = {
	Blue = Color3.fromRGB(10, 132, 255),
	Accent = Color3.fromRGB(10, 132, 255),
	Active = Color3.fromRGB(10, 132, 255),
	Warning = Color3.fromRGB(255, 159, 10),
	Success = Color3.fromRGB(48, 209, 88),
	Destructive = Color3.fromRGB(255, 69, 58),
}

local container = nil
local rootTrove = nil
local boundWindow = nil
local orderCounter = 0
local active = {}
local byId = {}

local function topOffset()
	local y = 0
	pcall(function()
		y = GuiService:GetGuiInset().Y
	end)
	pcall(function()
		y = math.max(y, GuiService.TopbarInset.Max.Y)
	end)
	return math.max(y, 58) + 12
end

function Notification.BindWindow(winObj)
	boundWindow = winObj
end

function Notification.Init(overlayLayer, trove)
	rootTrove = trove
	if container and container.Parent then
		container:Destroy()
	end
	table.clear(active)
	table.clear(byId)

	container = InstanceUtil.Create("Frame", {
		Name = "NotificationStack",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -EDGE, 0, topOffset()),
		Size = UDim2.new(0, WIDTH, 1, -(topOffset() + EDGE)),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 700,
		Parent = overlayLayer,
	})

	InstanceUtil.AddListLayout(
		container,
		GAP,
		Enum.FillDirection.Vertical,
		Enum.SortOrder.LayoutOrder,
		Enum.HorizontalAlignment.Right,
		Enum.VerticalAlignment.Top
	)

	if rootTrove then
		rootTrove:Add(container)
	end
end

local function measureText(text, fontSize, font, maxW, maxH)
	if not text or text == "" then
		return 0
	end
	local ok, size = pcall(function()
		return TextService:GetTextSize(text, fontSize, font, Vector2.new(maxW, maxH))
	end)
	return ok and math.ceil(size.Y) or 18
end

local function formatElapsed(sec)
	sec = math.max(0, math.floor(sec))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%02d:%02d", m, s)
end

local function resolveIconConstructor(iconName)
	local key = string.lower(tostring(iconName or "Bell"))
	if key == "warning" or key == "alert" or key == "warn" then
		return Icons.Warning, "Warning"
	elseif key == "info" then
		return Icons.Info, "Blue"
	elseif key == "check" or key == "checkmark" or key == "success" then
		return Icons.Checkmark, "Success"
	elseif key == "activity" or key == "live" or key == "bolt" then
		return Icons.Activity, "Blue"
	elseif key == "search" then
		return Icons.Search, nil
	end
	return Icons.Bell, nil
end

local function resolveToneColor(tone, theme)
	if typeof(tone) == "Color3" then
		return tone
	end
	if type(tone) == "string" then
		if TONE_COLORS[tone] then
			if (tone == "Blue" or tone == "Accent" or tone == "Active") and theme and theme.ToggleOnBg then
				return theme.ToggleOnBg
			end
			return TONE_COLORS[tone]
		end
	end
	return theme and theme.TextPrimary or Color3.fromRGB(238, 238, 240)
end

local function resolveWindow(winOverride)
	if winOverride and type(winOverride.NavigateTo) == "function" then
		return winOverride
	end
	if boundWindow and boundWindow.ScreenGui and boundWindow.ScreenGui.Parent then
		return boundWindow
	end
	return winOverride or boundWindow
end

function Notification.Notify(cfg)
	if not container or not container.Parent then
		return nil
	end

	cfg = cfg or {}
	local notifId = cfg.Id ~= nil and tostring(cfg.Id) or nil
	if notifId and byId[notifId] and not byId[notifId]._dismissed then
		byId[notifId]:Update(cfg)
		return byId[notifId]
	end

	orderCounter += 1

	local state = {
		Id = notifId,
		Style = tostring(cfg.Style or (cfg.Live and "LiveActivity") or "Banner"),
		Title = tostring(cfg.Title or "Notification"),
		Subtitle = cfg.Subtitle and tostring(cfg.Subtitle) or nil,
		Content = tostring(cfg.Content or cfg.Description or ""),
		Icon = cfg.Icon or (cfg.Live and "Activity" or "Bell"),
		IconColor = cfg.IconColor,
		Timestamp = cfg.Timestamp ~= nil and tostring(cfg.Timestamp) or "now",
		Trailing = cfg.Trailing and tostring(cfg.Trailing) or nil,
		StatusText = cfg.StatusText and tostring(cfg.StatusText) or nil,
		StatusTone = cfg.StatusTone or "Blue",
		Progress = type(cfg.Progress) == "number" and math.clamp(cfg.Progress, 0, 1) or nil,
		ProgressColor = cfg.ProgressColor,
		ProgressLeft = cfg.ProgressLeft and tostring(cfg.ProgressLeft) or nil,
		ProgressRight = cfg.ProgressRight and tostring(cfg.ProgressRight) or nil,
		Timer = cfg.Timer == true,
		StartClock = os.clock(),
		Live = cfg.Live == true or cfg.Style == "LiveActivity",
		Duration = cfg.Duration,
		Navigate = cfg.Navigate or cfg.Target,
		OnClick = cfg.OnClick,
		DismissOnClick = cfg.DismissOnClick,
		Buttons = type(cfg.Buttons) == "table" and cfg.Buttons or {},
		Window = cfg.Window,
	}

	if state.Duration == nil then
		if state.Live then
			state.Duration = 0
		elseif #state.Buttons > 0 then
			state.Duration = 7.5
		else
			state.Duration = 4.5
		end
	elseif state.Duration == false then
		state.Duration = 0
	else
		state.Duration = math.max(0, tonumber(state.Duration) or 0)
	end

	-- Standard Frame wrapper (never CanvasGroup Size=0, guaranteeing 100% GPU render + unclipped UIShadow)
	local wrapper = InstanceUtil.Create("Frame", {
		Name = "Toast",
		LayoutOrder = -orderCounter,
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 701,
		Parent = container,
	})

	local card = InstanceUtil.Create("Frame", {
		Name = "ToastCard",
		Position = UDim2.new(1, 44, 0, 0),
		Size = UDim2.new(1, 0, 0, 64),
		Active = true,
		ZIndex = 702,
		Parent = wrapper,
	})
	Pointer.RegisterSurface(card)
	InstanceUtil.AddCorner(card, RADIUS)
	Themes.Bind(card, {
		BackgroundColor3 = "PopoverBg",
	})
	card.BackgroundTransparency = 0.04
	local stroke = InstanceUtil.AddStroke(card, Color3.new(1, 1, 1), 1, 0.52)
	Themes.Bind(stroke, { Color = "Hairline" })
	GlassSurface.AddShadow(card, { Blur = 22, OffsetY = 8, Transparency = 0.42, LightTransparency = 0.72 })

	local cardScale = InstanceUtil.Create("UIScale", { Scale = 0.95, Parent = card })

	-- Leading 36x36 Squircle App Icon Badge anchored top-left (Apple HIG Notifications & Dynamic Island style)
	local iconBadge = InstanceUtil.Create("Frame", {
		Name = "AppIconBadge",
		Position = UDim2.new(0, 12, 0, 12),
		Size = UDim2.new(0, 36, 0, 36),
		BorderSizePixel = 0,
		ZIndex = 704,
		Parent = card,
	})
	InstanceUtil.AddCorner(iconBadge, 9)
	Themes.Bind(iconBadge, {
		BackgroundColor3 = "ControlBg",
		BackgroundTransparency = "ControlTransparency",
	})
	local badgeStroke = InstanceUtil.AddStroke(iconBadge, Color3.new(1, 1, 1), 1, 0.68)
	Themes.Bind(badgeStroke, { Color = "Hairline" })

	local activeIconHolder, activeIconParts = nil, nil
	local function rebuildIcon()
		if activeIconHolder and activeIconHolder.Parent then
			activeIconHolder:Destroy()
		end
		local ctor = resolveIconConstructor(state.Icon)
		local theme = Themes.Get()
		local color = typeof(state.IconColor) == "Color3" and state.IconColor or theme.TextPrimary
		activeIconHolder, activeIconParts = ctor(iconBadge, color, 17, 705)
		activeIconHolder.AnchorPoint = Vector2.new(0.5, 0.5)
		activeIconHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
	end
	rebuildIcon()

	-- Header: Subtitle (optional App/Tab context) + Title + Trailing Badge/Timestamp + Hover Close
	local subLbl = InstanceUtil.Create("TextLabel", {
		Name = "SubtitleLabel",
		Position = UDim2.new(0, 58, 0, 10),
		Size = UDim2.new(1, -138, 0, 13),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextSize = 10.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = false,
		ZIndex = 704,
		Parent = card,
	})
	Themes.Bind(subLbl, { TextColor3 = "TextSecondary" })

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Name = "TitleLabel",
		Position = UDim2.new(0, 58, 0, 11),
		Size = UDim2.new(1, -138, 0, 17),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = state.Title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 704,
		Parent = card,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	local timeLbl = InstanceUtil.Create("TextLabel", {
		Name = "Timestamp",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 12),
		Size = UDim2.new(0, 68, 0, 14),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = state.Timestamp,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 704,
		Parent = card,
	})
	Themes.Bind(timeLbl, { TextColor3 = "TextMuted" })

	-- Hover-revealed macOS circular close button (18x18)
	local closeBtn = InstanceUtil.Create("TextButton", {
		Name = "CloseButton",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.new(0, 18, 0, 18),
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 720,
		Parent = card,
	})
	Pointer.Bind(closeBtn, "PointingHand")
	InstanceUtil.AddCorner(closeBtn, 9)
	Themes.Bind(closeBtn, { BackgroundColor3 = "ControlHover" })

	local closeIcon, closeParts = Icons.Close(closeBtn, Themes.Get().TextPrimary, 8, 721)
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

	local descLbl = InstanceUtil.Create("TextLabel", {
		Name = "BodyLabel",
		Position = UDim2.new(0, 58, 0, 30),
		Size = UDim2.new(1, -72, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = state.Content,
		TextSize = 12,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = false,
		ZIndex = 704,
		Parent = card,
	})
	Themes.Bind(descLbl, { TextColor3 = "TextSecondary" })

	-- Live Activity Progress Container (track + animated fill + optional left/right captions)
	local progressHolder = InstanceUtil.Create("Frame", {
		Name = "ProgressHolder",
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -24, 0, 22),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 704,
		Parent = card,
	})

	local progressTrack = InstanceUtil.Create("Frame", {
		Name = "ProgressTrack",
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, 5),
		BorderSizePixel = 0,
		ZIndex = 705,
		Parent = progressHolder,
	})
	InstanceUtil.AddCorner(progressTrack, 99)
	Themes.Bind(progressTrack, { BackgroundColor3 = "SliderTrackBg" })

	local progressFill = InstanceUtil.Create("Frame", {
		Name = "ProgressFill",
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 706,
		Parent = progressTrack,
	})
	InstanceUtil.AddCorner(progressFill, 99)

	local progLeftLbl = InstanceUtil.Create("TextLabel", {
		Name = "ProgressLeftLabel",
		Position = UDim2.new(0, 0, 0, 8),
		Size = UDim2.new(0.65, 0, 0, 13),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "",
		TextSize = 10.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 705,
		Parent = progressHolder,
	})
	Themes.Bind(progLeftLbl, { TextColor3 = "TextMuted" })

	local progRightLbl = InstanceUtil.Create("TextLabel", {
		Name = "ProgressRightLabel",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 8),
		Size = UDim2.new(0.35, 0, 0, 13),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextSize = 10.5,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 705,
		Parent = progressHolder,
	})
	Themes.Bind(progRightLbl, { TextColor3 = "TextSecondary" })

	-- Action Buttons Container (Apple HIG: 1-2 buttons side-by-side, 3-4 buttons in 2x2 grid)
	local actionsHolder = InstanceUtil.Create("Frame", {
		Name = "ActionsRow",
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -24, 0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 716,
		Parent = card,
	})

	-- Card-wide background click area sits ABOVE static labels (704) and BELOW CloseButton (720) & ActionButtons (716)
	local hit = InstanceUtil.Create("TextButton", {
		Name = "BannerHitArea",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 710,
		Parent = card,
	})

	local handle = {
		_dismissed = false,
	}
	local hovered = false
	local remaining = state.Duration

	local function refreshTrailingText()
		if state.Timer then
			timeLbl.Text = formatElapsed(os.clock() - state.StartClock)
		else
			timeLbl.Text = state.Timestamp
		end
		timeLbl.Visible = not hovered
		titleLbl.Size = UDim2.new(1, -106, 0, 17)
		subLbl.Size = UDim2.new(1, -106, 0, 13)
	end

	local function dismiss()
		if handle._dismissed then
			return
		end
		handle._dismissed = true
		if state.Id and byId[state.Id] == handle then
			byId[state.Id] = nil
		end
		local idx = table.find(active, handle)
		if idx then
			table.remove(active, idx)
		end
		if not wrapper.Parent then
			return
		end
		Spring.Tween(card, { Position = UDim2.new(1, 44, 0, 0) }, MOTION.SlideOut)
		Spring.Tween(cardScale, { Scale = 0.96 }, MOTION.SlideOut)
		task.delay(0.22, function()
			if not wrapper.Parent then
				return
			end
			wrapper.ClipsDescendants = true
			Spring.Tween(wrapper, { Size = UDim2.new(1, 0, 0, 0) }, MOTION.Collapse)
			task.delay(0.21, function()
				if wrapper.Parent then
					wrapper:Destroy()
				end
			end)
		end)
	end
	handle.Dismiss = dismiss

	local actionBtnStyleUpdaters = {}
	local syncHover = nil

	local function applyTheme(theme)
		theme = theme or Themes.Get()
		local iconColor = typeof(state.IconColor) == "Color3" and state.IconColor or theme.TextPrimary
		Icons.SetColor(activeIconParts, iconColor)
		Icons.SetColor(closeParts, theme.TextPrimary)
		progressFill.BackgroundColor3 = resolveToneColor(state.ProgressColor or "Blue", theme)
		for _, fn in ipairs(actionBtnStyleUpdaters) do
			fn(theme)
		end
	end

	local function buildButtons(animateHeight)
		for _, child in ipairs(actionsHolder:GetChildren()) do
			child:Destroy()
		end
		table.clear(actionBtnStyleUpdaters)

		local btns = state.Buttons or {}
		local count = math.min(#btns, 2) -- Always max 2 side-by-side buttons per notification
		if count == 0 then
			actionsHolder.Visible = false
			actionsHolder.Size = UDim2.new(1, -24, 0, 0)
			return 0
		end

		local btnH = 28
		local gap = 6
		local rows = 1
		local totalH = btnH
		actionsHolder.Visible = true
		actionsHolder.Size = UDim2.new(1, -24, 0, totalH)

		for i = 1, count do
			local bCfg = btns[i]
			if type(bCfg) == "string" then
				bCfg = { Title = bCfg }
			end
			local labelText = tostring(bCfg.Title or bCfg.Text or "Action")
			local bStyle = tostring(bCfg.Style or "Default")

			local colsInRow
			local colIdx
			local rowIdx
			if count <= 2 then
				colsInRow = count
				colIdx = i - 1
				rowIdx = 0
			else
				rowIdx = (i <= 2) and 0 or 1
				colsInRow = (rowIdx == 0) and 2 or (count - 2)
				colIdx = (rowIdx == 0) and (i - 1) or (i - 3)
			end

			local widthScale = 1 / colsInRow
			local gapPx = gap * (colsInRow - 1) / colsInRow
			local leftGapOffset = colIdx * (gap / colsInRow)

			local btn = InstanceUtil.Create("TextButton", {
				Name = "NotifAction_" .. i,
				Position = UDim2.new(colIdx * widthScale, leftGapOffset, 0, rowIdx * (btnH + gap)),
				Size = UDim2.new(widthScale, -gapPx, 0, btnH),
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Font = (bStyle == "Primary" or bStyle == "Accent" or bStyle == "Destructive") and Enum.Font.GothamSemibold or Enum.Font.GothamMedium,
				Text = labelText,
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 718,
				Parent = actionsHolder,
			})
			Pointer.Bind(btn, "PointingHand")
			InstanceUtil.AddCorner(btn, 8)
			local btnStroke = InstanceUtil.AddStroke(btn, Color3.new(1, 1, 1), 1, 0.72)

			local function styleBtn(theme, isOver)
				theme = theme or Themes.Get()
				if bStyle == "Primary" or bStyle == "Accent" then
					local accent = theme.ToggleOnBg or TONE_COLORS.Blue
					btn.BackgroundColor3 = isOver and accent:Lerp(Color3.new(1, 1, 1), 0.14) or accent
					btn.BackgroundTransparency = 0
					btn.TextColor3 = Color3.new(1, 1, 1)
					btnStroke.Transparency = 1
				elseif bStyle == "Destructive" then
					btn.BackgroundColor3 = isOver and theme.ControlHover or theme.ControlBg
					btn.BackgroundTransparency = isOver and 0.04 or 0.16
					btn.TextColor3 = TONE_COLORS.Destructive
					btnStroke.Color = theme.Hairline
					btnStroke.Transparency = 0.65
				else
					btn.BackgroundColor3 = isOver and theme.ControlHover or theme.ControlBg
					btn.BackgroundTransparency = isOver and 0.04 or 0.14
					btn.TextColor3 = theme.TextPrimary
					btnStroke.Color = theme.Hairline
					btnStroke.Transparency = 0.65
				end
			end

			styleBtn(Themes.Get(), false)
			table.insert(actionBtnStyleUpdaters, function(theme)
				styleBtn(theme, false)
			end)

			btn.MouseEnter:Connect(function()
				hovered = true
				styleBtn(Themes.Get(), true)
			end)
			btn.MouseLeave:Connect(function()
				styleBtn(Themes.Get(), false)
				if syncHover then syncHover() end
			end)

			btn.MouseButton1Click:Connect(function()
				local win = resolveWindow(state.Window)
				if bCfg.Enable then
					local targetFlag = type(bCfg.Enable) == "table" and bCfg.Enable.Flag or bCfg.Enable
					local targetVal = type(bCfg.Enable) == "table" and bCfg.Enable.Value
					if targetVal == nil then targetVal = true end
					local opts = win and win.Library and win.Library.Options
					local ctrl = opts and opts[targetFlag]
					if ctrl then
						if type(ctrl.SetEnabled) == "function" then
							ctrl:SetEnabled(targetVal)
						elseif type(ctrl.SetValue) == "function" then
							ctrl:SetValue(targetVal)
						end
					end
				end
				if bCfg.Navigate or bCfg.Target or bCfg.Tab then
					if win and type(win.NavigateTo) == "function" then
						win:NavigateTo(bCfg.Navigate or bCfg.Target or bCfg.Tab)
					end
				end
				if type(bCfg.Callback) == "function" then
					task.spawn(bCfg.Callback, handle, btn)
				end
				if bCfg.Dismiss ~= false and not bCfg.KeepOpen then
					dismiss()
				end
			end)
		end

		return totalH
	end

	local function layoutCard(animate)
		local hasSub = state.Subtitle ~= nil and state.Subtitle ~= ""
		subLbl.Visible = hasSub
		subLbl.Text = state.Subtitle or ""
		if hasSub then
			subLbl.Position = UDim2.new(0, 58, 0, 10)
			titleLbl.Position = UDim2.new(0, 58, 0, 23)
		else
			titleLbl.Position = UDim2.new(0, 58, 0, 12)
		end
		titleLbl.Text = state.Title

		local headerBottomY = hasSub and 42 or 31
		local cursorY = math.max(headerBottomY, 34)

		if state.Content ~= "" then
			local bodyH = math.clamp(measureText(state.Content, 12, Enum.Font.Gotham, WIDTH - 72, 130), 16, 110)
			descLbl.Position = UDim2.new(0, 58, 0, cursorY)
			descLbl.Size = UDim2.new(1, -72, 0, bodyH)
			descLbl.Text = state.Content
			descLbl.Visible = true
			cursorY += bodyH + 8
		else
			descLbl.Visible = false
		end

		-- Ensure content starts below the 36x36 leading icon (12 + 36 = 48 + 8 = 56) before full-width blocks
		cursorY = math.max(cursorY, 56)

		if state.Progress ~= nil then
			local hasCaps = (state.ProgressLeft and state.ProgressLeft ~= "") or (state.ProgressRight and state.ProgressRight ~= "")
			local progH = hasCaps and 22 or 8
			progressHolder.Position = UDim2.new(0, 12, 0, cursorY)
			progressHolder.Size = UDim2.new(1, -24, 0, progH)
			progressHolder.Visible = true
			progLeftLbl.Text = state.ProgressLeft or ""
			progRightLbl.Text = state.ProgressRight or string.format("%d%%", math.round(state.Progress * 100))
			progLeftLbl.Visible = hasCaps
			progRightLbl.Visible = hasCaps
			Spring.Tween(progressFill, { Size = UDim2.new(math.clamp(state.Progress, 0, 1), 0, 1, 0) }, "Snappy")
			cursorY += progH + 8
		else
			progressHolder.Visible = false
		end

		local btnTotalH = buildButtons(animate)
		if btnTotalH > 0 then
			actionsHolder.Position = UDim2.new(0, 12, 0, cursorY)
			cursorY += btnTotalH + 10
		else
			cursorY += 2
		end

		local targetH = math.clamp(cursorY + 2, 62, 340) -- Apple Snippets HIG max concise height <= 340pt
		refreshTrailingText()
		applyTheme(Themes.Get())

		if animate and wrapper.Parent then
			Spring.Tween(wrapper, { Size = UDim2.new(1, 0, 0, targetH) }, MOTION.Resize)
			Spring.Tween(card, { Size = UDim2.new(1, 0, 0, targetH) }, MOTION.Resize)
		else
			wrapper.Size = UDim2.new(1, 0, 0, targetH)
			card.Size = UDim2.new(1, 0, 0, targetH)
		end
	end

	layoutCard(false)

	local themeConn = Themes.OnChanged(function(theme)
		applyTheme(theme)
	end)

	local oldDismiss = handle.Dismiss
	handle.Dismiss = function()
		pcall(function()
			themeConn:Disconnect()
		end)
		oldDismiss()
	end

	function handle:Update(patch)
		if handle._dismissed or type(patch) ~= "table" then
			return handle
		end
		if patch.Title ~= nil then state.Title = tostring(patch.Title) end
		if patch.Subtitle ~= nil then state.Subtitle = patch.Subtitle ~= "" and tostring(patch.Subtitle) or nil end
		if patch.Content ~= nil or patch.Description ~= nil then
			state.Content = tostring(patch.Content or patch.Description or "")
		end
		if patch.Icon ~= nil then
			state.Icon = patch.Icon
			state.IconColor = patch.IconColor
			rebuildIcon()
		elseif patch.IconColor ~= nil then
			state.IconColor = patch.IconColor
		end
		if patch.Trailing ~= nil then state.Trailing = patch.Trailing ~= "" and tostring(patch.Trailing) or nil end
		if patch.Timestamp ~= nil then state.Timestamp = tostring(patch.Timestamp) end
		if patch.StatusText ~= nil then state.StatusText = patch.StatusText ~= "" and tostring(patch.StatusText) or nil end
		if patch.StatusTone ~= nil then state.StatusTone = patch.StatusTone end
		if patch.Progress ~= nil then
			state.Progress = patch.Progress ~= false and math.clamp(tonumber(patch.Progress) or 0, 0, 1) or nil
		end
		if patch.ProgressColor ~= nil then state.ProgressColor = patch.ProgressColor end
		if patch.ProgressLeft ~= nil then state.ProgressLeft = patch.ProgressLeft ~= "" and tostring(patch.ProgressLeft) or nil end
		if patch.ProgressRight ~= nil then state.ProgressRight = patch.ProgressRight ~= "" and tostring(patch.ProgressRight) or nil end
		if patch.Timer ~= nil then state.Timer = patch.Timer == true end
		if patch.Buttons ~= nil then state.Buttons = type(patch.Buttons) == "table" and patch.Buttons or {} end
		if patch.Duration ~= nil then
			state.Duration = patch.Duration == false and 0 or math.max(0, tonumber(patch.Duration) or 0)
			remaining = state.Duration
		end
		if patch.Navigate ~= nil or patch.Target ~= nil then
			state.Navigate = patch.Navigate or patch.Target
		end
		layoutCard(true)
		return handle
	end

	function handle:SetProgress(value, trailingOrRight)
		local patch = { Progress = value }
		if trailingOrRight ~= nil then
			if state.ProgressLeft then
				patch.ProgressRight = tostring(trailingOrRight)
			else
				patch.Trailing = tostring(trailingOrRight)
			end
		end
		return handle:Update(patch)
	end

	function handle:SetStatus(text, tone)
		return handle:Update({ StatusText = text, StatusTone = tone or "Blue" })
	end

	function handle:End(finalCfg)
		if handle._dismissed then return end
		local patch = type(finalCfg) == "table" and table.clone(finalCfg) or {}
		patch.Timer = false
		if patch.Icon == nil then patch.Icon = "Check" end
		if patch.Trailing == nil then patch.Trailing = "Done" end
		if patch.StatusTone == nil then patch.StatusTone = "Success" end
		if patch.Duration == nil then patch.Duration = 2.4 end
		handle:Update(patch)
		return handle
	end

	Spring.Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, MOTION.SlideIn)
	Spring.Tween(cardScale, { Scale = 1 }, MOTION.Pop)

	syncHover = function()
		if handle._dismissed then return end
		local mp = UserInputService:GetMouseLocation()
		local win = resolveWindow(state.Window)
		local winGui = win and win.ScreenGui
		if winGui then
			local inset = winGui.IgnoreGuiInset and Vector2.zero or GuiService:GetGuiInset()
			mp = mp + winGui.AbsolutePosition - inset
		end
		local ap, as = card.AbsolutePosition, card.AbsoluteSize
		local inside = (mp.X >= ap.X and mp.X <= ap.X + as.X and mp.Y >= ap.Y and mp.Y <= ap.Y + as.Y)
		hovered = inside
		closeBtn.Visible = inside
		refreshTrailingText()
	end

	card.MouseEnter:Connect(function()
		hovered = true
		closeBtn.Visible = true
		refreshTrailingText()
	end)
	card.MouseLeave:Connect(syncHover)
	hit.MouseEnter:Connect(function()
		hovered = true
		closeBtn.Visible = true
		refreshTrailingText()
	end)
	hit.MouseLeave:Connect(syncHover)
	closeBtn.MouseEnter:Connect(function()
		hovered = true
		closeBtn.Visible = true
	end)
	closeBtn.MouseButton1Click:Connect(function()
		handle.Dismiss()
	end)

	hit.MouseButton1Click:Connect(function()
		if type(state.OnClick) == "function" then
			task.spawn(state.OnClick, handle)
		end
		if state.Navigate then
			local win = resolveWindow(state.Window)
			if win and type(win.NavigateTo) == "function" then
				win:NavigateTo(state.Navigate)
			end
			if state.DismissOnClick ~= false and not state.Live then
				handle.Dismiss()
			end
		elseif state.DismissOnClick ~= false and not state.Live and #state.Buttons == 0 then
			handle.Dismiss()
		end
	end)

	if notifId then
		byId[notifId] = handle
	end
	table.insert(active, handle)
	while #active > Notification.MaxVisible do
		local oldest = active[1]
		if oldest == handle then
			break
		end
		-- Prefer evicting non-Live notifications first so persistent Live Activities stay visible
		local evictTarget = oldest
		if oldest.Live then
			for _, item in ipairs(active) do
				if item ~= handle and not item.Live then
					evictTarget = item
					break
				end
			end
		end
		evictTarget.Dismiss()
		if evictTarget == oldest and #active > Notification.MaxVisible then
			break
		end
	end
	handle.Live = state.Live

	task.spawn(function()
		local last = os.clock()
		local lastSec = -1
		while not handle._dismissed and wrapper.Parent do
			task.wait(0.1)
			local now = os.clock()
			if state.Timer then
				local sec = math.floor(now - state.StartClock)
				if sec ~= lastSec then
					lastSec = sec
					refreshTrailingText()
				end
			end
			if not hovered and state.Duration > 0 then
				remaining -= (now - last)
				if remaining <= 0 then
					handle.Dismiss()
					break
				end
			end
			last = now
		end
	end)

	return handle
end

function Notification.LiveActivity(cfg)
	cfg = type(cfg) == "table" and table.clone(cfg) or {}
	cfg.Style = "LiveActivity"
	cfg.Live = true
	if cfg.Duration == nil then
		cfg.Duration = 0
	end
	if cfg.Timer == nil then
		cfg.Timer = true
	end
	return Notification.Notify(cfg)
end

function Notification.Snippet(cfg)
	cfg = type(cfg) == "table" and table.clone(cfg) or {}
	cfg.Style = "Snippet"
	return Notification.Notify(cfg)
end

return Notification
