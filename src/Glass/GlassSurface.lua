--!nocheck
-- Glass/GlassSurface.lua: Apple iOS 26 Liquid Glass materials, diagonal specular rims & layered shadows

local Lighting = game:GetService("Lighting")

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")

local GlassSurface = {}

local Spring = require("Motion/Spring")

-- Glass Quality (Eintrag #9) = how the glass is RENDERED, never a global dimmer:
--   High   blur 14, full translucent materials
--   Medium blur 9,  full translucent materials
--   Low    blur 5,  near-solid cards/controls/popovers (cheap)
--   Off    no blur at all, solid cards/controls/popovers
-- The world blur additionally needs the "Background Blur" switch (worldBlurEnabled). The dim +
-- vignette layer is its own opt-in ("Background Dimming", default OFF) and the window background
-- transparency is its own override, so no quality step can darken the whole screen.
local qualityLevel = "High" -- "High" | "Medium" | "Low" | "Off"
local worldBlurEnabled = true -- Backdrop blur is part of the glass look (default ON since Eintrag #6)
local dimEnabled = false -- Dim + vignette behind the window, opt-in since Eintrag #9
local windowTransOverride = nil -- nil = theme WindowTransparency; else 0..MAX_WINDOW_TRANS
local backdropActive = false
local managedBlur = nil
local blurToken = 0

local BLUR_SIZE = { High = 14, Medium = 9, Low = 5, Off = 0 }
local MAX_WINDOW_TRANS = 0.9 -- keep a trace of fill so text stays readable
local BLUR_NAME = "AppleGlassUI_BackdropBlur"

local function ensureBlur()
	if managedBlur and managedBlur.Parent then
		return managedBlur
	end
	local existing = Lighting:FindFirstChild(BLUR_NAME)
	if existing and existing:IsA("BlurEffect") then
		managedBlur = existing
	else
		managedBlur = Instance.new("BlurEffect")
		managedBlur.Name = BLUR_NAME
		managedBlur.Size = 0
		managedBlur.Parent = Lighting
	end
	return managedBlur
end

-- Backdrop layer (Eintrag #7): full-screen dim + edge vignette CanvasGroup that sits behind the
-- window inside our own ScreenGui. A Lighting BlurEffect alone is nearly invisible over flat game
-- scenes (ocean/sky) and behind an almost opaque window, so the dim layer is what actually lifts
-- the window off the game. Fades with the blur (open/restore = in, minimize = out).
local backdropGroup = nil
local dimToken = 0
local blurGuard = nil
local blurGuardTarget = nil

local function syncBackdropLayer()
	if not (backdropGroup and backdropGroup.Parent) then
		return
	end
	dimToken += 1
	local myToken = dimToken
	local show = backdropActive and dimEnabled
	backdropGroup:SetAttribute("Shown", show) -- cheap state probe for live debugging
	if show then
		backdropGroup.Visible = true
		Spring.Tween(backdropGroup, { GroupTransparency = 0 }, "Gentle")
	else
		local hideTween = Spring.Tween(backdropGroup, { GroupTransparency = 1 }, "WindowMinimize")
		local function finishHide()
			if myToken == dimToken and backdropGroup and backdropGroup.Parent and not (backdropActive and dimEnabled) then
				backdropGroup.Visible = false
			end
		end
		if hideTween then
			hideTween.Completed:Once(finishHide)
		else
			finishHide()
		end
	end
end

function GlassSurface.CreateBackdrop(screenGui, zIndex)
	local group = InstanceUtil.Create("CanvasGroup", {
		Name = "Backdrop",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
		Active = false,
		ZIndex = zIndex or 1,
		Parent = screenGui,
	})
	local dim = InstanceUtil.Create("Frame", {
		Name = "Dim",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.68,
		BorderSizePixel = 0,
		Active = false,
		Parent = group,
	})
	Themes.Bind(dim, {
		BackgroundColor3 = function(theme)
			return theme.BackdropDim or Color3.fromRGB(0, 0, 0)
		end,
		BackgroundTransparency = function(theme)
			return theme.BackdropDimTrans or 0.68
		end,
	})
	-- Vignette: two crossed linear gradients (opaque edges -> clear centre); corners get both
	for _, rot in ipairs({ 0, 90 }) do
		local v = InstanceUtil.Create("Frame", {
			Name = "Vignette" .. rot,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.62,
			BorderSizePixel = 0,
			Active = false,
			Parent = group,
		})
		Themes.Bind(v, {
			BackgroundColor3 = function(theme)
				return theme.BackdropDim or Color3.fromRGB(0, 0, 0)
			end,
			BackgroundTransparency = function(theme)
				return theme.BackdropVignetteTrans or 0.62
			end,
		})
		InstanceUtil.Create("UIGradient", {
			Rotation = rot,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.32, 1),
				NumberSequenceKeypoint.new(0.68, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Parent = v,
		})
	end
	backdropGroup = group
	syncBackdropLayer()
	return group
end

-- Smoothly fades our own named BlurEffect in/out (never touches other Lighting effects)
local function syncBlur()
	syncBackdropLayer()
	local target = 0
	if worldBlurEnabled and backdropActive then
		target = BLUR_SIZE[qualityLevel] or 0
	end
	blurToken += 1
	local myToken = blurToken
	if target > 0 then
		local blur = ensureBlur()
		blur.Enabled = true
		-- Guard: if anything (game script, stale session) switches our blur off while the window is
		-- open, switch it back on. Only our own named effect, one connection, no polling loop.
		if blurGuard == nil or not blurGuard.Connected or blurGuardTarget ~= blur then
			if blurGuard then
				blurGuard:Disconnect()
			end
			blurGuardTarget = blur
			blurGuard =blur:GetPropertyChangedSignal("Enabled"):Connect(function()
				if not blur.Enabled and worldBlurEnabled and backdropActive and (BLUR_SIZE[qualityLevel] or 0) > 0 then
					blur.Enabled = true
				end
			end)
		end
		Spring.Tween(blur, { Size = target }, "Gentle")
	elseif managedBlur and managedBlur.Parent then
		local tween = Spring.Tween(managedBlur, { Size = 0 }, "Gentle")
		local function finish()
			if myToken == blurToken and managedBlur and managedBlur.Parent then
				managedBlur.Enabled = false
			end
		end
		if tween then
			tween.Completed:Once(finish)
		else
			finish()
		end
	end
end

function GlassSurface.SetQuality(level)
	if level == "High" or level == "Medium" or level == "Low" or level == "Off" then
		qualityLevel = level
		syncBlur()
		Themes.Refresh() -- material translucency depends on the quality level
	end
end

function GlassSurface.SetBackgroundDim(enabled)
	dimEnabled = enabled == true
	syncBackdropLayer()
end

function GlassSurface.GetBackgroundDim()
	return dimEnabled
end

-- 0 = opaque window background, MAX_WINDOW_TRANS = most see-through; nil = theme default
function GlassSurface.SetWindowTransparency(value)
	if type(value) == "number" then
		windowTransOverride = math.clamp(value, 0, MAX_WINDOW_TRANS)
	else
		windowTransOverride = nil
	end
	Themes.Refresh()
end

function GlassSurface.GetWindowTransparency()
	return windowTransOverride or Themes.Get().WindowTransparency
end

-- Effective fill transparency of the window shell (content pane / sidebar). The sidebar keeps the
-- theme's offset above the content pane so it still reads as the lighter vibrancy column.
function GlassSurface.WindowSurfaceTransparency(theme, token)
	local base = theme[token] or 0
	if windowTransOverride == nil then
		return base
	end
	local offset = base - (theme.WindowTransparency or 0)
	return math.clamp(windowTransOverride + offset, 0, 0.95)
end

function GlassSurface.GetQuality()
	return qualityLevel
end

function GlassSurface.SetWorldBlur(enabled)
	worldBlurEnabled = enabled == true
	syncBlur()
end

function GlassSurface.GetWorldBlur()
	return worldBlurEnabled
end

function GlassSurface.SetBackdropBlurActive(active)
	backdropActive = active == true
	syncBlur()
end

function GlassSurface.DestroyBackdropBlur()
	blurToken += 1
	backdropActive = false
	if backdropGroup then
		Spring.Stop(backdropGroup)
	end
	if blurGuard then
		blurGuard:Disconnect()
		blurGuard = nil
	end
	backdropGroup = nil
	if managedBlur then
		Spring.Stop(managedBlur)
		pcall(function()
			managedBlur:Destroy()
		end)
		managedBlur = nil
	end
	-- Hot-reload safety: remove a stale blur left by a previous session (only our own named effect)
	local stale = Lighting:FindFirstChild(BLUR_NAME)
	if stale and stale:IsA("BlurEffect") then
		pcall(function()
			stale:Destroy()
		end)
	end
end

function GlassSurface.AddShadow(targetFrame, optsOrRadius, zIndex)
	local opts = type(optsOrRadius) == "table" and optsOrRadius or {
		Radius = type(optsOrRadius) == "number" and optsOrRadius or 12,
		Blur = 28,
		OffsetY = 8,
		Transparency = 0.56,
		LightTransparency = 0.78,
	}

	local darkTrans = opts.Transparency or 0.56
	local lightTrans = opts.LightTransparency or 0.78

	local ok, uiShadow = pcall(function()
		local s = Instance.new("UIShadow")
		s.Name = "MacShadow"
		s.Color = Color3.new(0, 0, 0)
		s.BlurRadius = UDim.new(0, opts.Blur or 28)
		s.Offset = UDim2.new(0, 0, 0, opts.OffsetY or 8)
		s.Spread = UDim2.new(0, opts.Spread or 0, 0, opts.Spread or 0)
		s.Enabled = true
		s.Parent = targetFrame
		return s
	end)

	if ok and uiShadow then
		Themes.Bind(uiShadow, {
			Transparency = function(theme)
				return theme.IsLight and lightTrans or darkTrans
			end,
		})
		return uiShadow
	end

	-- Fallback 9-slice soft shadow if UIShadow is unavailable
	local img = InstanceUtil.Create("ImageLabel", {
		Name = "SoftShadow9Slice",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, opts.OffsetY or 8),
		Size = UDim2.new(1, 36, 1, 36),
		Image = "rbxassetid://6015897843",
		ImageColor3 = Color3.new(0, 0, 0),
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = zIndex or 5,
		Parent = targetFrame,
	})
	Themes.Bind(img, {
		ImageTransparency = function(theme)
			return theme.IsLight and lightTrans or darkTrans
		end,
	})
	return img
end

function GlassSurface.Apply(frame, opts)
	opts = opts or {}
	local radius = opts.Radius or 14
	local role = opts.Role or "Card" -- "Window" | "Sidebar" | "Card" | "Popover" | "Control"

	InstanceUtil.AddCorner(frame, radius)

	local bgToken = "CardBg"
	local trToken = "CardTransparency"
	if role == "Window" then
		bgToken = "WindowBg"
		trToken = "WindowTransparency"
	elseif role == "Sidebar" then
		bgToken = "SidebarBg"
		trToken = "SidebarTransparency"
	elseif role == "Popover" then
		bgToken = "PopoverBg"
		trToken = "PopoverTransparency"
	elseif role == "Control" then
		bgToken = "ControlBg"
		trToken = "ControlTransparency"
	elseif role == "ValuePill" then
		bgToken = "ValuePillBg"
		trToken = "ValuePillTransparency"
	end

	Themes.Bind(frame, {
		BackgroundColor3 = bgToken,
		BackgroundTransparency = function(theme)
			if role == "Window" or role == "Sidebar" then
				return GlassSurface.WindowSurfaceTransparency(theme, trToken)
			end
			if qualityLevel == "Off" then
				return 0
			elseif qualityLevel == "Low" then
				return math.min(theme[trToken], 0.05)
			end
			return theme[trToken]
		end,
	})

	local stroke = InstanceUtil.AddStroke(frame, Color3.new(1, 1, 1), opts.StrokeThickness or 1, 0.78)
	Themes.Bind(stroke, {
		Color = opts.HairlineStroke and "Hairline" or "SpecularStroke",
		Transparency = function(theme)
			if opts.HairlineStroke then
				return 0.25
			end
			return theme.SpecularTransparency
		end,
	})

	if opts.SpecularGradient ~= false then
		local grad = Instance.new("UIGradient")
		grad.Rotation = 45 -- iOS 26 top-left diagonal rim catchlight
		grad.Parent = stroke
		Themes.Bind(grad, {
			Transparency = function(theme)
				return NumberSequence.new({
					NumberSequenceKeypoint.new(0, theme.SpecularTopTrans or 0.55),
					NumberSequenceKeypoint.new(0.48, theme.SpecularMidTrans or 0.88),
					NumberSequenceKeypoint.new(1, theme.SpecularBotTrans or 0.74),
				})
			end,
		})
	end

	-- Subtle internal sheen gradient on floating glass shells (Window, Sidebar, Popover)
	if opts.SurfaceSheen or role == "Window" or role == "Sidebar" or role == "Popover" then
		local sheen = Instance.new("UIGradient")
		sheen.Rotation = 115
		sheen.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(235, 240, 250)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(218, 224, 238)),
		})
		sheen.Parent = frame
	end

	return stroke
end

return GlassSurface
