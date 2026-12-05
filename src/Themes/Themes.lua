--!nocheck
-- Themes/Themes.lua: Pure Monochrome MacBook Frosted Glass Themes (Black, Dark Grey, Light Grey, White)

local Signal = require("Core/Signal")

local Themes = {}

local Definitions = {
	MacBookDark = {
		Name = "MacBookDark",
		IsLight = false,
		WindowBg = Color3.fromRGB(22, 22, 24),
		WindowTransparency = 0.16,
		SidebarBg = Color3.fromRGB(16, 16, 18),
		SidebarTransparency = 0.20,
		CardBg = Color3.fromRGB(32, 32, 34),
		CardTransparency = 0.28,
		CardHover = Color3.fromRGB(44, 44, 46),
		ControlBg = Color3.fromRGB(42, 42, 45),
		ControlTransparency = 0.32,
		ControlHover = Color3.fromRGB(58, 58, 62),
		PopoverBg = Color3.fromRGB(24, 24, 26),
		PopoverTransparency = 0.08,
		ValuePillBg = Color3.fromRGB(18, 18, 20),
		ValuePillTransparency = 0.18,
		Hairline = Color3.fromRGB(56, 56, 60),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.80,
		SpecularTopTrans = 0.68,
		SpecularMidTrans = 0.90,
		SpecularBotTrans = 0.82,
		Accent = Color3.fromRGB(242, 242, 245),
		AccentInverse = Color3.fromRGB(18, 18, 20),
		ElevatedPillBg = Color3.fromRGB(66, 66, 70),
		Success = Color3.fromRGB(235, 235, 240),
		Purple = Color3.fromRGB(200, 200, 205),
		Warning = Color3.fromRGB(210, 210, 215),
		Danger = Color3.fromRGB(220, 220, 225),
		ToggleOnBg = Color3.fromRGB(236, 236, 240),
		ToggleOffBg = Color3.fromRGB(54, 54, 58),
		ToggleThumbOn = Color3.fromRGB(20, 20, 22),
		ToggleThumbOff = Color3.fromRGB(180, 180, 186),
		SliderFill = Color3.fromRGB(245, 245, 248),
		SliderFillTransparency = 0.72,
		SliderEdge = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(245, 245, 247),
		TextSecondary = Color3.fromRGB(176, 176, 182),
		TextMuted = Color3.fromRGB(124, 124, 130),
		PillPrimaryBg = Color3.fromRGB(245, 245, 247),
		PillPrimaryText = Color3.fromRGB(16, 16, 18),
		KnobColor = Color3.fromRGB(245, 245, 247),
		ScrollBar = Color3.fromRGB(148, 148, 154),
	},

	MacBookBlack = {
		Name = "MacBookBlack",
		IsLight = false,
		WindowBg = Color3.fromRGB(10, 10, 11),
		WindowTransparency = 0.12,
		SidebarBg = Color3.fromRGB(6, 6, 7),
		SidebarTransparency = 0.14,
		CardBg = Color3.fromRGB(18, 18, 20),
		CardTransparency = 0.22,
		CardHover = Color3.fromRGB(28, 28, 31),
		ControlBg = Color3.fromRGB(26, 26, 28),
		ControlTransparency = 0.26,
		ControlHover = Color3.fromRGB(40, 40, 44),
		PopoverBg = Color3.fromRGB(12, 12, 14),
		PopoverTransparency = 0.06,
		ValuePillBg = Color3.fromRGB(8, 8, 10),
		ValuePillTransparency = 0.14,
		Hairline = Color3.fromRGB(40, 40, 44),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.82,
		SpecularTopTrans = 0.70,
		SpecularMidTrans = 0.92,
		SpecularBotTrans = 0.84,
		Accent = Color3.fromRGB(255, 255, 255),
		AccentInverse = Color3.fromRGB(10, 10, 12),
		ElevatedPillBg = Color3.fromRGB(48, 48, 52),
		Success = Color3.fromRGB(242, 242, 245),
		Purple = Color3.fromRGB(210, 210, 214),
		Warning = Color3.fromRGB(220, 220, 224),
		Danger = Color3.fromRGB(230, 230, 234),
		ToggleOnBg = Color3.fromRGB(245, 245, 248),
		ToggleOffBg = Color3.fromRGB(38, 38, 42),
		ToggleThumbOn = Color3.fromRGB(10, 10, 12),
		ToggleThumbOff = Color3.fromRGB(165, 165, 172),
		SliderFill = Color3.fromRGB(255, 255, 255),
		SliderFillTransparency = 0.74,
		SliderEdge = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(250, 250, 252),
		TextSecondary = Color3.fromRGB(172, 172, 178),
		TextMuted = Color3.fromRGB(115, 115, 122),
		PillPrimaryBg = Color3.fromRGB(255, 255, 255),
		PillPrimaryText = Color3.fromRGB(10, 10, 12),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(132, 132, 138),
	},

	MacBookGrey = {
		Name = "MacBookGrey",
		IsLight = true,
		WindowBg = Color3.fromRGB(216, 216, 220),
		WindowTransparency = 0.16,
		SidebarBg = Color3.fromRGB(202, 202, 207),
		SidebarTransparency = 0.20,
		CardBg = Color3.fromRGB(232, 232, 236),
		CardTransparency = 0.22,
		CardHover = Color3.fromRGB(220, 220, 225),
		ControlBg = Color3.fromRGB(222, 222, 226),
		ControlTransparency = 0.24,
		ControlHover = Color3.fromRGB(206, 206, 212),
		PopoverBg = Color3.fromRGB(236, 236, 240),
		PopoverTransparency = 0.06,
		ValuePillBg = Color3.fromRGB(244, 244, 247),
		ValuePillTransparency = 0.14,
		Hairline = Color3.fromRGB(176, 176, 182),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.42,
		SpecularTopTrans = 0.22,
		SpecularMidTrans = 0.72,
		SpecularBotTrans = 0.50,
		Accent = Color3.fromRGB(28, 28, 30),
		AccentInverse = Color3.fromRGB(248, 248, 250),
		ElevatedPillBg = Color3.fromRGB(188, 188, 194),
		Success = Color3.fromRGB(36, 36, 40),
		Purple = Color3.fromRGB(68, 68, 74),
		Warning = Color3.fromRGB(58, 58, 64),
		Danger = Color3.fromRGB(48, 48, 54),
		ToggleOnBg = Color3.fromRGB(34, 34, 38),
		ToggleOffBg = Color3.fromRGB(176, 176, 182),
		ToggleThumbOn = Color3.fromRGB(250, 250, 252),
		ToggleThumbOff = Color3.fromRGB(246, 246, 248),
		SliderFill = Color3.fromRGB(36, 36, 40),
		SliderFillTransparency = 0.78,
		SliderEdge = Color3.fromRGB(28, 28, 30),
		TextPrimary = Color3.fromRGB(20, 20, 22),
		TextSecondary = Color3.fromRGB(74, 74, 80),
		TextMuted = Color3.fromRGB(112, 112, 118),
		PillPrimaryBg = Color3.fromRGB(24, 24, 26),
		PillPrimaryText = Color3.fromRGB(248, 248, 250),
		KnobColor = Color3.fromRGB(24, 24, 26),
		ScrollBar = Color3.fromRGB(130, 130, 136),
	},

	MacBookWhite = {
		Name = "MacBookWhite",
		IsLight = true,
		WindowBg = Color3.fromRGB(248, 248, 250),
		WindowTransparency = 0.12,
		SidebarBg = Color3.fromRGB(238, 238, 242),
		SidebarTransparency = 0.16,
		CardBg = Color3.fromRGB(255, 255, 255),
		CardTransparency = 0.14,
		CardHover = Color3.fromRGB(244, 244, 247),
		ControlBg = Color3.fromRGB(242, 242, 246),
		ControlTransparency = 0.16,
		ControlHover = Color3.fromRGB(228, 228, 233),
		PopoverBg = Color3.fromRGB(252, 252, 254),
		PopoverTransparency = 0.04,
		ValuePillBg = Color3.fromRGB(255, 255, 255),
		ValuePillTransparency = 0.08,
		Hairline = Color3.fromRGB(214, 214, 220),
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.30,
		SpecularTopTrans = 0.14,
		SpecularMidTrans = 0.65,
		SpecularBotTrans = 0.42,
		Accent = Color3.fromRGB(22, 22, 24),
		AccentInverse = Color3.fromRGB(255, 255, 255),
		ElevatedPillBg = Color3.fromRGB(224, 224, 230),
		Success = Color3.fromRGB(28, 28, 32),
		Purple = Color3.fromRGB(60, 60, 66),
		Warning = Color3.fromRGB(52, 52, 58),
		Danger = Color3.fromRGB(40, 40, 46),
		ToggleOnBg = Color3.fromRGB(24, 24, 26),
		ToggleOffBg = Color3.fromRGB(198, 198, 204),
		ToggleThumbOn = Color3.fromRGB(255, 255, 255),
		ToggleThumbOff = Color3.fromRGB(255, 255, 255),
		SliderFill = Color3.fromRGB(28, 28, 30),
		SliderFillTransparency = 0.82,
		SliderEdge = Color3.fromRGB(22, 22, 24),
		TextPrimary = Color3.fromRGB(18, 18, 20),
		TextSecondary = Color3.fromRGB(82, 82, 88),
		TextMuted = Color3.fromRGB(128, 128, 134),
		PillPrimaryBg = Color3.fromRGB(22, 22, 24),
		PillPrimaryText = Color3.fromRGB(255, 255, 255),
		KnobColor = Color3.fromRGB(22, 22, 24),
		ScrollBar = Color3.fromRGB(148, 148, 154),
	},
}

local currentName = "MacBookDark"
local changedSignal = Signal.new()
local bindings = {}

function Themes.ClearBindings()
	table.clear(bindings)
end

function Themes.Get(name)
	return Definitions[name or currentName] or Definitions.MacBookDark
end

function Themes.GetCurrentName()
	return currentName
end

function Themes.GetThemeNames()
	return { "MacBookDark", "MacBookBlack", "MacBookGrey", "MacBookWhite" }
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
