--!nocheck
-- Themes/Themes.lua: Apple iOS 26 / macOS 26 Liquid Glass design tokens & reactive binding

local Signal = require("Core/Signal")

local Themes = {}

local Definitions = {
	AppleGlassDark = {
		Name = "AppleGlassDark",
		IsLight = false,
		WindowBg = Color3.fromRGB(20, 22, 30),
		WindowTransparency = 0.10,
		SidebarBg = Color3.fromRGB(28, 31, 42),
		SidebarTransparency = 0.14,
		CardBg = Color3.fromRGB(28, 32, 42),
		CardTransparency = 0.22,
		CardHover = Color3.fromRGB(38, 43, 56),
		ControlBg = Color3.fromRGB(36, 40, 54),
		ControlTransparency = 0.26,
		ControlHover = Color3.fromRGB(48, 54, 72),
		PopoverBg = Color3.fromRGB(26, 29, 39),
		PopoverTransparency = 0.04,
		ValuePillBg = Color3.fromRGB(20, 23, 31),
		ValuePillTransparency = 0.16,
		Hairline = Color3.fromRGB(54, 60, 78),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.72,
		SpecularTopTrans = 0.58,
		SpecularMidTrans = 0.88,
		SpecularBotTrans = 0.76,
		Accent = Color3.fromRGB(0, 145, 255), -- iOS 26 Dark Blue (#0091FF)
		AccentGradientEnd = Color3.fromRGB(56, 189, 248),
		AccentSoft = Color3.fromRGB(24, 92, 165),
		Success = Color3.fromRGB(48, 209, 88), -- iOS 26 Green (#30D158)
		Purple = Color3.fromRGB(191, 90, 242),
		Warning = Color3.fromRGB(255, 214, 10),
		Danger = Color3.fromRGB(255, 66, 69), -- iOS 26 Red (#FF4245)
		TextPrimary = Color3.fromRGB(245, 247, 252),
		TextSecondary = Color3.fromRGB(180, 188, 206),
		TextMuted = Color3.fromRGB(126, 134, 152),
		PillPrimaryBg = Color3.fromRGB(245, 247, 252),
		PillPrimaryText = Color3.fromRGB(16, 18, 25),
		ToggleOffBg = Color3.fromRGB(64, 68, 82),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(150, 160, 184),
	},

	ObsidianGlass = {
		Name = "ObsidianGlass",
		IsLight = false,
		WindowBg = Color3.fromRGB(12, 14, 20),
		WindowTransparency = 0.06,
		SidebarBg = Color3.fromRGB(17, 20, 28),
		SidebarTransparency = 0.08,
		CardBg = Color3.fromRGB(20, 23, 32),
		CardTransparency = 0.16,
		CardHover = Color3.fromRGB(28, 32, 44),
		ControlBg = Color3.fromRGB(25, 29, 40),
		ControlTransparency = 0.18,
		ControlHover = Color3.fromRGB(35, 40, 54),
		PopoverBg = Color3.fromRGB(16, 18, 26),
		PopoverTransparency = 0.03,
		ValuePillBg = Color3.fromRGB(12, 14, 20),
		ValuePillTransparency = 0.12,
		Hairline = Color3.fromRGB(42, 48, 62),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.78,
		SpecularTopTrans = 0.65,
		SpecularMidTrans = 0.90,
		SpecularBotTrans = 0.80,
		Accent = Color3.fromRGB(10, 132, 255),
		AccentGradientEnd = Color3.fromRGB(90, 200, 250),
		AccentSoft = Color3.fromRGB(20, 82, 165),
		Success = Color3.fromRGB(48, 209, 88),
		Purple = Color3.fromRGB(191, 90, 242),
		Warning = Color3.fromRGB(255, 214, 10),
		Danger = Color3.fromRGB(255, 69, 58),
		TextPrimary = Color3.fromRGB(248, 249, 252),
		TextSecondary = Color3.fromRGB(164, 173, 192),
		TextMuted = Color3.fromRGB(104, 112, 130),
		PillPrimaryBg = Color3.fromRGB(244, 246, 250),
		PillPrimaryText = Color3.fromRGB(12, 14, 18),
		ToggleOffBg = Color3.fromRGB(52, 56, 70),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(126, 136, 158),
	},

	AppleGlassLight = {
		Name = "AppleGlassLight",
		IsLight = true,
		WindowBg = Color3.fromRGB(242, 244, 249),
		WindowTransparency = 0.12,
		SidebarBg = Color3.fromRGB(250, 251, 255),
		SidebarTransparency = 0.16,
		CardBg = Color3.fromRGB(255, 255, 255),
		CardTransparency = 0.20,
		CardHover = Color3.fromRGB(246, 248, 253),
		ControlBg = Color3.fromRGB(234, 238, 246),
		ControlTransparency = 0.18,
		ControlHover = Color3.fromRGB(224, 229, 240),
		PopoverBg = Color3.fromRGB(252, 253, 255),
		PopoverTransparency = 0.04,
		ValuePillBg = Color3.fromRGB(255, 255, 255),
		ValuePillTransparency = 0.12,
		Hairline = Color3.fromRGB(205, 212, 226),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.25,
		SpecularTopTrans = 0.08,
		SpecularMidTrans = 0.72,
		SpecularBotTrans = 0.42,
		Accent = Color3.fromRGB(0, 136, 255), -- iOS 26 Light Blue (#0088FF)
		AccentGradientEnd = Color3.fromRGB(64, 168, 255),
		AccentSoft = Color3.fromRGB(140, 196, 255),
		Success = Color3.fromRGB(52, 199, 89),
		Purple = Color3.fromRGB(175, 82, 222),
		Warning = Color3.fromRGB(245, 166, 0),
		Danger = Color3.fromRGB(255, 56, 60),
		TextPrimary = Color3.fromRGB(24, 26, 34),
		TextSecondary = Color3.fromRGB(82, 92, 112),
		TextMuted = Color3.fromRGB(128, 138, 158),
		PillPrimaryBg = Color3.fromRGB(22, 25, 34),
		PillPrimaryText = Color3.fromRGB(250, 251, 255),
		ToggleOffBg = Color3.fromRGB(196, 204, 220),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(140, 150, 170),
	},

	VisionOSFrost = {
		Name = "VisionOSFrost",
		IsLight = false,
		WindowBg = Color3.fromRGB(36, 41, 54),
		WindowTransparency = 0.18,
		SidebarBg = Color3.fromRGB(46, 52, 68),
		SidebarTransparency = 0.20,
		CardBg = Color3.fromRGB(48, 54, 72),
		CardTransparency = 0.26,
		CardHover = Color3.fromRGB(60, 68, 88),
		ControlBg = Color3.fromRGB(54, 62, 82),
		ControlTransparency = 0.28,
		ControlHover = Color3.fromRGB(68, 76, 98),
		PopoverBg = Color3.fromRGB(34, 39, 52),
		PopoverTransparency = 0.06,
		ValuePillBg = Color3.fromRGB(28, 32, 44),
		ValuePillTransparency = 0.20,
		Hairline = Color3.fromRGB(98, 110, 138),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.62,
		SpecularTopTrans = 0.42,
		SpecularMidTrans = 0.80,
		SpecularBotTrans = 0.65,
		Accent = Color3.fromRGB(90, 200, 255),
		AccentGradientEnd = Color3.fromRGB(145, 225, 255),
		AccentSoft = Color3.fromRGB(56, 140, 190),
		Success = Color3.fromRGB(52, 211, 153),
		Purple = Color3.fromRGB(192, 132, 252),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(248, 113, 113),
		TextPrimary = Color3.fromRGB(250, 252, 255),
		TextSecondary = Color3.fromRGB(194, 204, 224),
		TextMuted = Color3.fromRGB(146, 158, 182),
		PillPrimaryBg = Color3.fromRGB(246, 248, 252),
		PillPrimaryText = Color3.fromRGB(18, 22, 30),
		ToggleOffBg = Color3.fromRGB(82, 90, 112),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(180, 192, 215),
	},
}

local currentName = "AppleGlassDark"
local changedSignal = Signal.new()
local bindings = setmetatable({}, { __mode = "k" })

function Themes.Get(name)
	return Definitions[name or currentName] or Definitions.AppleGlassDark
end

function Themes.GetCurrentName()
	return currentName
end

function Themes.GetThemeNames()
	return { "AppleGlassDark", "ObsidianGlass", "AppleGlassLight", "VisionOSFrost" }
end

function Themes.Bind(instance, propMap)
	if typeof(instance) ~= "Instance" then
		return
	end
	bindings[instance] = propMap
	local theme = Themes.Get()
	for prop, tokenOrFn in pairs(propMap) do
		local val = type(tokenOrFn) == "function" and tokenOrFn(theme) or theme[tokenOrFn]
		if val ~= nil then
			pcall(function()
				instance[prop] = val
			end)
		end
	end
end

function Themes.SetTheme(name)
	if not Definitions[name] then
		return false
	end
	currentName = name
	local theme = Definitions[name]
	for inst, propMap in pairs(bindings) do
		if typeof(inst) == "Instance" and inst.Parent then
			for prop, tokenOrFn in pairs(propMap) do
				local val = type(tokenOrFn) == "function" and tokenOrFn(theme) or theme[tokenOrFn]
				if val ~= nil then
					pcall(function()
						inst[prop] = val
					end)
				end
			end
		else
			bindings[inst] = nil
		end
	end
	changedSignal:Fire(theme, name)
	return true
end

function Themes.OnChanged(fn)
	return changedSignal:Connect(fn)
end

return Themes
