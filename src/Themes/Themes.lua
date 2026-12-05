--!nocheck
-- Themes/Themes.lua: Apple Glassy theme tokens & reactive property binding

local Signal = require("Core/Signal")

local Themes = {}

local Definitions = {
	AppleGlassDark = {
		Name = "AppleGlassDark",
		IsLight = false,
		WindowBg = Color3.fromRGB(24, 27, 34),
		WindowTransparency = 0.08,
		SidebarBg = Color3.fromRGB(15, 17, 23),
		SidebarTransparency = 0.04,
		CardBg = Color3.fromRGB(32, 36, 46),
		CardTransparency = 0.16,
		CardHover = Color3.fromRGB(40, 45, 58),
		ControlBg = Color3.fromRGB(25, 29, 38),
		ControlTransparency = 0.14,
		ControlHover = Color3.fromRGB(36, 41, 53),
		PopoverBg = Color3.fromRGB(22, 25, 33),
		PopoverTransparency = 0.04,
		Hairline = Color3.fromRGB(48, 54, 70),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.88,
		Accent = Color3.fromRGB(56, 189, 248), -- Vibrant Sky Blue
		AccentSoft = Color3.fromRGB(34, 118, 168),
		Success = Color3.fromRGB(34, 197, 94),
		Purple = Color3.fromRGB(168, 85, 247),
		Warning = Color3.fromRGB(250, 204, 21),
		Danger = Color3.fromRGB(239, 68, 68),
		TextPrimary = Color3.fromRGB(245, 247, 251),
		TextSecondary = Color3.fromRGB(165, 174, 192),
		TextMuted = Color3.fromRGB(115, 124, 143),
		PillPrimaryBg = Color3.fromRGB(244, 246, 250),
		PillPrimaryText = Color3.fromRGB(16, 18, 24),
		ToggleOffBg = Color3.fromRGB(52, 58, 74),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(140, 152, 176),
	},

	ObsidianGlass = {
		Name = "ObsidianGlass",
		IsLight = false,
		WindowBg = Color3.fromRGB(13, 15, 20),
		WindowTransparency = 0.05,
		SidebarBg = Color3.fromRGB(9, 10, 14),
		SidebarTransparency = 0.02,
		CardBg = Color3.fromRGB(21, 24, 32),
		CardTransparency = 0.12,
		CardHover = Color3.fromRGB(28, 32, 42),
		ControlBg = Color3.fromRGB(17, 20, 27),
		ControlTransparency = 0.10,
		ControlHover = Color3.fromRGB(27, 31, 41),
		PopoverBg = Color3.fromRGB(15, 17, 23),
		PopoverTransparency = 0.03,
		Hairline = Color3.fromRGB(38, 43, 56),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.90,
		Accent = Color3.fromRGB(10, 132, 255), -- Apple System Blue
		AccentSoft = Color3.fromRGB(20, 82, 165),
		Success = Color3.fromRGB(48, 209, 88),
		Purple = Color3.fromRGB(191, 90, 242),
		Warning = Color3.fromRGB(255, 214, 10),
		Danger = Color3.fromRGB(255, 69, 58),
		TextPrimary = Color3.fromRGB(248, 249, 252),
		TextSecondary = Color3.fromRGB(152, 160, 178),
		TextMuted = Color3.fromRGB(98, 106, 122),
		PillPrimaryBg = Color3.fromRGB(242, 244, 248),
		PillPrimaryText = Color3.fromRGB(12, 14, 18),
		ToggleOffBg = Color3.fromRGB(44, 48, 60),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(120, 130, 150),
	},

	AppleGlassLight = {
		Name = "AppleGlassLight",
		IsLight = true,
		WindowBg = Color3.fromRGB(242, 244, 249),
		WindowTransparency = 0.10,
		SidebarBg = Color3.fromRGB(230, 234, 242),
		SidebarTransparency = 0.06,
		CardBg = Color3.fromRGB(255, 255, 255),
		CardTransparency = 0.14,
		CardHover = Color3.fromRGB(247, 249, 253),
		ControlBg = Color3.fromRGB(235, 239, 247),
		ControlTransparency = 0.12,
		ControlHover = Color3.fromRGB(224, 229, 240),
		PopoverBg = Color3.fromRGB(250, 251, 255),
		PopoverTransparency = 0.04,
		Hairline = Color3.fromRGB(205, 212, 226),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.35,
		Accent = Color3.fromRGB(0, 122, 255),
		AccentSoft = Color3.fromRGB(130, 188, 255),
		Success = Color3.fromRGB(40, 205, 65),
		Purple = Color3.fromRGB(175, 82, 222),
		Warning = Color3.fromRGB(245, 166, 0),
		Danger = Color3.fromRGB(255, 59, 48),
		TextPrimary = Color3.fromRGB(22, 25, 34),
		TextSecondary = Color3.fromRGB(82, 92, 112),
		TextMuted = Color3.fromRGB(128, 138, 158),
		PillPrimaryBg = Color3.fromRGB(20, 24, 34),
		PillPrimaryText = Color3.fromRGB(250, 251, 255),
		ToggleOffBg = Color3.fromRGB(196, 204, 220),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(140, 150, 170),
	},

	VisionOSFrost = {
		Name = "VisionOSFrost",
		IsLight = false,
		WindowBg = Color3.fromRGB(38, 43, 56),
		WindowTransparency = 0.18,
		SidebarBg = Color3.fromRGB(28, 32, 43),
		SidebarTransparency = 0.14,
		CardBg = Color3.fromRGB(52, 58, 75),
		CardTransparency = 0.24,
		CardHover = Color3.fromRGB(64, 72, 92),
		ControlBg = Color3.fromRGB(42, 48, 63),
		ControlTransparency = 0.22,
		ControlHover = Color3.fromRGB(56, 63, 82),
		PopoverBg = Color3.fromRGB(34, 39, 52),
		PopoverTransparency = 0.08,
		Hairline = Color3.fromRGB(98, 110, 138),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.78,
		Accent = Color3.fromRGB(100, 210, 255),
		AccentSoft = Color3.fromRGB(56, 140, 190),
		Success = Color3.fromRGB(52, 211, 153),
		Purple = Color3.fromRGB(192, 132, 252),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(248, 113, 113),
		TextPrimary = Color3.fromRGB(250, 252, 255),
		TextSecondary = Color3.fromRGB(190, 200, 220),
		TextMuted = Color3.fromRGB(142, 154, 178),
		PillPrimaryBg = Color3.fromRGB(246, 248, 252),
		PillPrimaryText = Color3.fromRGB(18, 22, 30),
		ToggleOffBg = Color3.fromRGB(78, 86, 108),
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
