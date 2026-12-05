--!nocheck
-- Components/Notification.lua: 1:1 macOS Sonoma / Sequoia Top-Right Notification Banners

local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")

local Notification = {}

Notification.ProgressStyle = "None"
Notification.MaxVisible = 5

local WIDTH = 352
local EDGE = 18
local GAP = 10
local RADIUS = 16

local MOTION = {
	SlideIn = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Pop = TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	SlideOut = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
	Collapse = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
}

local container = nil
local rootTrove = nil
local orderCounter = 0
local active = {}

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

function Notification.Init(overlayLayer, trove)
	rootTrove = trove
	if container and container.Parent then
		container:Destroy()
	end
	table.clear(active)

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

local function measureBody(text)
	if text == "" then
		return 0
	end
	local ok, size = pcall(function()
		return TextService:GetTextSize(text, 12, Enum.Font.Gotham, Vector2.new(WIDTH - 76, 120))
	end)
	return math.clamp(ok and math.ceil(size.Y) or 18, 16, 68)
end

function Notification.Notify(cfg)
	if not container or not container.Parent then
		return nil
	end

	cfg = cfg or {}
	local title = tostring(cfg.Title or "Notification")
	local desc = tostring(cfg.Content or cfg.Description or "")
	local duration = tonumber(cfg.Duration) or 4.5

	local descH = measureBody(desc)
	local cardH = math.clamp(38 + (descH > 0 and (descH + 4) or 0), 62, 108)

	orderCounter += 1

	-- Standard Frame wrapper (never CanvasGroup Size=0, guaranteeing 100% GPU render + unclipped UIShadow)
	local wrapper = InstanceUtil.Create("Frame", {
		Name = "Toast",
		LayoutOrder = -orderCounter,
		Size = UDim2.new(1, 0, 0, cardH),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 701,
		Parent = container,
	})

	local card = InstanceUtil.Create("Frame", {
		Name = "ToastCard",
		Position = UDim2.new(1, 44, 0, 0),
		Size = UDim2.new(1, 0, 0, cardH),
		ZIndex = 702,
		Parent = wrapper,
	})
	InstanceUtil.AddCorner(card, RADIUS)
	Themes.Bind(card, {
		BackgroundColor3 = "PopoverBg",
		BackgroundTransparency = "PopoverTransparency",
	})
	local stroke = InstanceUtil.AddStroke(card, Color3.new(1, 1, 1), 1, 0.72)
	Themes.Bind(stroke, { Color = "Hairline" })
	GlassSurface.AddShadow(card, { Blur = 20, OffsetY = 6, Transparency = 0.60, LightTransparency = 0.78 })

	local cardScale = InstanceUtil.Create("UIScale", { Scale = 0.95, Parent = card })

	-- Leading 36x36 Squircle App Icon Badge (Radius = 9)
	local iconBadge = InstanceUtil.Create("Frame", {
		Name = "AppIconBadge",
		Position = UDim2.new(0, 12, 0.5, -18),
		Size = UDim2.new(0, 36, 0, 36),
		BorderSizePixel = 0,
		ZIndex = 703,
		Parent = card,
	})
	InstanceUtil.AddCorner(iconBadge, 9)
	Themes.Bind(iconBadge, {
		BackgroundColor3 = "ControlBg",
		BackgroundTransparency = "ControlTransparency",
	})
	local badgeStroke = InstanceUtil.AddStroke(iconBadge, Color3.new(1, 1, 1), 1, 0.74)
	Themes.Bind(badgeStroke, { Color = "Hairline" })

	local bellIcon, bellParts = Icons.Bell(iconBadge, Themes.Get().TextPrimary, 16, 704)
	bellIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	bellIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

	local themeConn = Themes.OnChanged(function(theme)
		Icons.SetColor(bellParts, theme.TextPrimary)
	end)

	-- Title (13px Bold) + "now" timestamp top-right + wrapped Content
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 58, 0, 11),
		Size = UDim2.new(1, -106, 0, 17),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 703,
		Parent = card,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	local timeLbl = InstanceUtil.Create("TextLabel", {
		Name = "Timestamp",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 12),
		Size = UDim2.new(0, 36, 0, 14),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "now",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 703,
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
		ZIndex = 712,
		Parent = card,
	})
	InstanceUtil.AddCorner(closeBtn, 9)
	Themes.Bind(closeBtn, { BackgroundColor3 = "ControlHover" })

	local closeIcon, closeParts = Icons.Close(closeBtn, Themes.Get().TextPrimary, 8, 713)
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

	local themeCloseConn = Themes.OnChanged(function(theme)
		Icons.SetColor(closeParts, theme.TextPrimary)
	end)

	if descH > 0 then
		local descLbl = InstanceUtil.Create("TextLabel", {
			Position = UDim2.new(0, 58, 0, 30),
			Size = UDim2.new(1, -72, 0, descH),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = desc,
			TextSize = 12,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 703,
			Parent = card,
		})
		Themes.Bind(descLbl, { TextColor3 = "TextSecondary" })
	end

	-- Optional subtle hover detector / click-to-dismiss
	local hit = InstanceUtil.Create("TextButton", {
		Name = "BannerHitArea",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 710,
		Parent = card,
	})

	Spring.Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, MOTION.SlideIn)
	Spring.Tween(cardScale, { Scale = 1 }, MOTION.Pop)

	local handle = {}
	local dismissed = false
	local hovered = false
	local remaining = duration

	local function dismiss()
		if dismissed then
			return
		end
		dismissed = true
		pcall(function()
			themeConn:Disconnect()
			themeCloseConn:Disconnect()
		end)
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

	hit.MouseEnter:Connect(function()
		hovered = true
		timeLbl.Visible = false
		closeBtn.Visible = true
	end)
	hit.MouseLeave:Connect(function()
		hovered = false
		closeBtn.Visible = false
		timeLbl.Visible = true
	end)
	closeBtn.MouseButton1Click:Connect(dismiss)
	hit.MouseButton1Click:Connect(dismiss)

	table.insert(active, handle)
	while #active > Notification.MaxVisible do
		active[1].Dismiss()
	end

	task.spawn(function()
		local last = os.clock()
		while not dismissed and wrapper.Parent do
			task.wait(0.1)
			local now = os.clock()
			if not hovered then
				remaining -= (now - last)
				if remaining <= 0 then
					dismiss()
					break
				end
			end
			last = now
		end
	end)

	return handle
end

return Notification
