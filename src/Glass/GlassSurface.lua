--!nocheck
-- Glass/GlassSurface.lua: Apple iOS 26 Liquid Glass materials, diagonal specular rims & layered shadows

local Lighting = game:GetService("Lighting")

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")

local GlassSurface = {}

local qualityLevel = "High" -- "High" | "Medium" | "Low" | "Off"
local worldBlurEnabled = false
local managedBlur = nil

local function syncBlur(active)
	if worldBlurEnabled and qualityLevel == "High" and active then
		if not managedBlur or not managedBlur.Parent then
			local existing = Lighting:FindFirstChild("AppleGlassUI_BackdropBlur")
			if existing and existing:IsA("BlurEffect") then
				managedBlur = existing
			else
				managedBlur = Instance.new("BlurEffect")
				managedBlur.Name = "AppleGlassUI_BackdropBlur"
				managedBlur.Parent = Lighting
			end
		end
		managedBlur.Size = 8
		managedBlur.Enabled = true
	else
		if managedBlur and managedBlur.Parent then
			managedBlur.Enabled = false
		end
	end
end

function GlassSurface.SetQuality(level)
	if level == "High" or level == "Medium" or level == "Low" or level == "Off" then
		qualityLevel = level
		if level ~= "High" then
			syncBlur(false)
		end
	end
end

function GlassSurface.GetQuality()
	return qualityLevel
end

function GlassSurface.SetWorldBlur(enabled)
	worldBlurEnabled = enabled == true
	syncBlur(worldBlurEnabled)
end

function GlassSurface.GetWorldBlur()
	return worldBlurEnabled
end

function GlassSurface.SetBackdropBlurActive(active)
	syncBlur(active)
end

function GlassSurface.DestroyBackdropBlur()
	if managedBlur then
		pcall(function()
			managedBlur:Destroy()
		end)
		managedBlur = nil
	end
end

function GlassSurface.AddShadow(parent, radius, zIndex)
	local shadowHolder = InstanceUtil.Create("Frame", {
		Name = "SoftShadow",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = zIndex or 5,
		Parent = parent,
	})

	local layers = {
		{ pad = 8, y = 2, trans = 0.84, r = (radius or 18) + 4 },
		{ pad = 18, y = 6, trans = 0.89, r = (radius or 18) + 9 },
		{ pad = 30, y = 12, trans = 0.94, r = (radius or 18) + 14 },
	}
	for i, l in ipairs(layers) do
		local halo = InstanceUtil.Create("Frame", {
			Name = "Halo_" .. tostring(i),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, l.y),
			Size = UDim2.new(1, l.pad, 1, l.pad),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = l.trans,
			BorderSizePixel = 0,
			ZIndex = (zIndex or 5) + i - 1,
			Parent = shadowHolder,
		})
		InstanceUtil.AddCorner(halo, l.r)
	end

	return shadowHolder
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
