--!nocheck
-- Glass/GlassSurface.lua: Apple Liquid Glass surface styling, specular edges, and safe backdrop blur

local Lighting = game:GetService("Lighting")

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")

local GlassSurface = {}

local qualityLevel = "High" -- "High" | "Medium" | "Low" | "Off"
local managedBlur = nil

local function ensureBlur(active)
	if qualityLevel == "High" and active then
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
		managedBlur.Size = 10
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
		if level ~= "High" and managedBlur and managedBlur.Parent then
			managedBlur.Enabled = false
		end
	end
end

function GlassSurface.GetQuality()
	return qualityLevel
end

function GlassSurface.SetBackdropBlurActive(active)
	ensureBlur(active)
end

function GlassSurface.DestroyBackdropBlur()
	if managedBlur then
		pcall(function()
			managedBlur:Destroy()
		end)
		managedBlur = nil
	end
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

	local stroke = InstanceUtil.AddStroke(frame, Color3.new(1, 1, 1), opts.StrokeThickness or 1, 0.88)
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
		grad.Rotation = 90
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.10),
			NumberSequenceKeypoint.new(0.45, 0.65),
			NumberSequenceKeypoint.new(1, 0.85),
		})
		grad.Parent = stroke
	end

	return stroke
end

return GlassSurface
