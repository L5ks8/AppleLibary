--!nocheck
-- Themes/Themes.lua: Native macOS Sonoma/Sequoia System Settings Themes + Accent Color System

local Signal = require("Core/Signal")

local Themes = {}

local AccentPresets = {
	Graphite = { Name = "Graphite", Dark = Color3.fromRGB(114, 114, 120), Light = Color3.fromRGB(118, 118, 124), Dot = Color3.fromRGB(122, 122, 128) },
	Blue = { Name = "Blue", Dark = Color3.fromRGB(10, 132, 255), Light = Color3.fromRGB(0, 122, 255), Dot = Color3.fromRGB(10, 132, 255) },
	Green = { Name = "Green", Dark = Color3.fromRGB(48, 209, 88), Light = Color3.fromRGB(52, 199, 89), Dot = Color3.fromRGB(48, 209, 88) },
	Purple = { Name = "Purple", Dark = Color3.fromRGB(191, 90, 242), Light = Color3.fromRGB(175, 82, 222), Dot = Color3.fromRGB(191, 90, 242) },
	Orange = { Name = "Orange", Dark = Color3.fromRGB(255, 159, 10), Light = Color3.fromRGB(255, 149, 0), Dot = Color3.fromRGB(255, 159, 10) },
	Red = { Name = "Red", Dark = Color3.fromRGB(255, 69, 58), Light = Color3.fromRGB(255, 59, 48), Dot = Color3.fromRGB(255, 69, 58) },
}

local AccentOrder = { "Graphite", "Blue", "Green", "Purple", "Orange", "Red" }

local Definitions = {
	MacBookDark = {
		Name = "MacBookDark",
		IsLight = false,
		WindowBg = Color3.fromRGB(30, 30, 32),
		WindowTransparency = 0.08,
		SidebarBg = Color3.fromRGB(38, 38, 40),
		SidebarTransparency = 0.14,
		CardBg = Color3.fromRGB(43, 43, 45),
		CardTransparency = 0.22,
		CardHover = Color3.fromRGB(56, 56, 59),
		ControlBg = Color3.fromRGB(68, 68, 72),
		ControlTransparency = 0.16,
		ControlHover = Color3.fromRGB(84, 84, 88),
		PopoverBg = Color3.fromRGB(40, 40, 42),
		PopoverTransparency = 0.06,
		ValuePillBg = Color3.fromRGB(64, 64, 68),
		ValuePillTransparency = 0.18,
		SidebarActiveBg = Color3.fromRGB(74, 74, 78),
		SidebarActiveTrans = 0.24,
		SidebarActiveText = Color3.fromRGB(255, 255, 255),
		Hairline = Color3.fromRGB(58, 58, 62),
		RowDivider = Color3.fromRGB(62, 62, 66),
		RowDividerTrans = 0.35,
		SearchBg = Color3.fromRGB(54, 54, 58),
		SearchTrans = 0.24,
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.86,
		SpecularTopTrans = 0.78,
		SpecularMidTrans = 0.90,
		SpecularBotTrans = 0.86,
		Accent = Color3.fromRGB(114, 114, 120),
		AccentInverse = Color3.fromRGB(255, 255, 255),
		ElevatedPillBg = Color3.fromRGB(74, 74, 78),
		ToggleOnBg = Color3.fromRGB(110, 110, 116),
		ToggleOffBg = Color3.fromRGB(64, 64, 68),
		ToggleThumbOn = Color3.fromRGB(255, 255, 255),
		ToggleThumbOff = Color3.fromRGB(220, 220, 224),
		CheckboxCheckedBg = Color3.fromRGB(110, 110, 116),
		CheckboxUncheckedBg = Color3.fromRGB(52, 52, 56),
		SliderTrackBg = Color3.fromRGB(58, 58, 62),
		SliderFill = Color3.fromRGB(245, 245, 247),
		SliderFillTransparency = 0.06,
		SliderEdge = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(238, 238, 240),
		TextSecondary = Color3.fromRGB(168, 168, 174),
		TextMuted = Color3.fromRGB(124, 124, 130),
		PillPrimaryBg = Color3.fromRGB(238, 238, 240),
		PillPrimaryText = Color3.fromRGB(24, 24, 26),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(130, 130, 136),
		BackdropDim = Color3.fromRGB(0, 0, 0),
		BackdropDimTrans = 0.68,
		BackdropVignetteTrans = 0.62,
	},

	MacBookBlack = {
		Name = "MacBookBlack",
		IsLight = false,
		WindowBg = Color3.fromRGB(14, 14, 16),
		WindowTransparency = 0.06,
		SidebarBg = Color3.fromRGB(20, 20, 22),
		SidebarTransparency = 0.12,
		CardBg = Color3.fromRGB(26, 26, 28),
		CardTransparency = 0.18,
		CardHover = Color3.fromRGB(38, 38, 41),
		ControlBg = Color3.fromRGB(48, 48, 52),
		ControlTransparency = 0.14,
		ControlHover = Color3.fromRGB(64, 64, 68),
		PopoverBg = Color3.fromRGB(22, 22, 24),
		PopoverTransparency = 0.05,
		ValuePillBg = Color3.fromRGB(44, 44, 48),
		ValuePillTransparency = 0.16,
		SidebarActiveBg = Color3.fromRGB(62, 62, 66),
		SidebarActiveTrans = 0.18,
		SidebarActiveText = Color3.fromRGB(255, 255, 255),
		Hairline = Color3.fromRGB(42, 42, 46),
		RowDivider = Color3.fromRGB(48, 48, 52),
		RowDividerTrans = 0.30,
		SearchBg = Color3.fromRGB(36, 36, 40),
		SearchTrans = 0.22,
		SpecularStroke = Color3.fromRGB(255, 255, 255),
		SpecularTransparency = 0.88,
		SpecularTopTrans = 0.80,
		SpecularMidTrans = 0.92,
		SpecularBotTrans = 0.88,
		Accent = Color3.fromRGB(102, 102, 108),
		AccentInverse = Color3.fromRGB(255, 255, 255),
		ElevatedPillBg = Color3.fromRGB(56, 56, 60),
		ToggleOnBg = Color3.fromRGB(104, 104, 110),
		ToggleOffBg = Color3.fromRGB(46, 46, 50),
		ToggleThumbOn = Color3.fromRGB(255, 255, 255),
		ToggleThumbOff = Color3.fromRGB(200, 200, 206),
		CheckboxCheckedBg = Color3.fromRGB(104, 104, 110),
		CheckboxUncheckedBg = Color3.fromRGB(36, 36, 40),
		SliderTrackBg = Color3.fromRGB(42, 42, 46),
		SliderFill = Color3.fromRGB(250, 250, 252),
		SliderFillTransparency = 0.04,
		SliderEdge = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(246, 246, 248),
		TextSecondary = Color3.fromRGB(165, 165, 171),
		TextMuted = Color3.fromRGB(115, 115, 122),
		PillPrimaryBg = Color3.fromRGB(248, 248, 250),
		PillPrimaryText = Color3.fromRGB(14, 14, 16),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(118, 118, 124),
		BackdropDim = Color3.fromRGB(0, 0, 0),
		BackdropDimTrans = 0.60,
		BackdropVignetteTrans = 0.54,
	},

	MacBookGrey = {
		Name = "MacBookGrey",
		IsLight = true,
		WindowBg = Color3.fromRGB(228, 228, 232),
		WindowTransparency = 0.10,
		SidebarBg = Color3.fromRGB(214, 214, 219),
		SidebarTransparency = 0.14,
		CardBg = Color3.fromRGB(238, 238, 242),
		CardTransparency = 0.16,
		CardHover = Color3.fromRGB(224, 224, 229),
		ControlBg = Color3.fromRGB(250, 250, 252),
		ControlTransparency = 0.06,
		ControlHover = Color3.fromRGB(240, 240, 244),
		PopoverBg = Color3.fromRGB(242, 242, 246),
		PopoverTransparency = 0.05,
		ValuePillBg = Color3.fromRGB(218, 218, 224),
		ValuePillTransparency = 0.14,
		SidebarActiveBg = Color3.fromRGB(132, 132, 138),
		SidebarActiveTrans = 0.14,
		SidebarActiveText = Color3.fromRGB(255, 255, 255),
		Hairline = Color3.fromRGB(186, 186, 192),
		RowDivider = Color3.fromRGB(198, 198, 204),
		RowDividerTrans = 0.25,
		SearchBg = Color3.fromRGB(198, 198, 204),
		SearchTrans = 0.30,
		SpecularStroke = Color3.fromRGB(160, 160, 166),
		SpecularTransparency = 0.55,
		SpecularTopTrans = 0.45,
		SpecularMidTrans = 0.65,
		SpecularBotTrans = 0.55,
		Accent = Color3.fromRGB(118, 118, 124),
		AccentInverse = Color3.fromRGB(255, 255, 255),
		ElevatedPillBg = Color3.fromRGB(244, 244, 247),
		ToggleOnBg = Color3.fromRGB(118, 118, 124),
		ToggleOffBg = Color3.fromRGB(186, 186, 192),
		ToggleThumbOn = Color3.fromRGB(255, 255, 255),
		ToggleThumbOff = Color3.fromRGB(255, 255, 255),
		CheckboxCheckedBg = Color3.fromRGB(118, 118, 124),
		CheckboxUncheckedBg = Color3.fromRGB(252, 252, 254),
		SliderTrackBg = Color3.fromRGB(198, 198, 204),
		SliderFill = Color3.fromRGB(98, 98, 104),
		SliderFillTransparency = 0.08,
		SliderEdge = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(24, 24, 26),
		TextSecondary = Color3.fromRGB(84, 84, 90),
		TextMuted = Color3.fromRGB(122, 122, 128),
		PillPrimaryBg = Color3.fromRGB(36, 36, 40),
		PillPrimaryText = Color3.fromRGB(250, 250, 252),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(142, 142, 148),
		BackdropDim = Color3.fromRGB(10, 10, 14),
		BackdropDimTrans = 0.78,
		BackdropVignetteTrans = 0.72,
	},

	MacBookWhite = {
		Name = "MacBookWhite",
		IsLight = true,
		WindowBg = Color3.fromRGB(245, 245, 247),
		WindowTransparency = 0.06,
		SidebarBg = Color3.fromRGB(235, 235, 238),
		SidebarTransparency = 0.10,
		CardBg = Color3.fromRGB(255, 255, 255),
		CardTransparency = 0.04,
		CardHover = Color3.fromRGB(246, 246, 248),
		ControlBg = Color3.fromRGB(255, 255, 255),
		ControlTransparency = 0.02,
		ControlHover = Color3.fromRGB(242, 242, 245),
		PopoverBg = Color3.fromRGB(248, 248, 250),
		PopoverTransparency = 0.04,
		ValuePillBg = Color3.fromRGB(232, 232, 236),
		ValuePillTransparency = 0.14,
		SidebarActiveBg = Color3.fromRGB(128, 128, 134),
		SidebarActiveTrans = 0.12,
		SidebarActiveText = Color3.fromRGB(255, 255, 255),
		Hairline = Color3.fromRGB(216, 216, 222),
		RowDivider = Color3.fromRGB(224, 224, 229),
		RowDividerTrans = 0.18,
		SearchBg = Color3.fromRGB(218, 218, 224),
		SearchTrans = 0.35,
		SpecularStroke = Color3.fromRGB(190, 190, 196),
		SpecularTransparency = 0.45,
		SpecularTopTrans = 0.35,
		SpecularMidTrans = 0.55,
		SpecularBotTrans = 0.45,
		Accent = Color3.fromRGB(116, 116, 122),
		AccentInverse = Color3.fromRGB(255, 255, 255),
		ElevatedPillBg = Color3.fromRGB(252, 252, 254),
		ToggleOnBg = Color3.fromRGB(116, 116, 122),
		ToggleOffBg = Color3.fromRGB(200, 200, 206),
		ToggleThumbOn = Color3.fromRGB(255, 255, 255),
		ToggleThumbOff = Color3.fromRGB(255, 255, 255),
		CheckboxCheckedBg = Color3.fromRGB(116, 116, 122),
		CheckboxUncheckedBg = Color3.fromRGB(255, 255, 255),
		SliderTrackBg = Color3.fromRGB(218, 218, 224),
		SliderFill = Color3.fromRGB(92, 92, 98),
		SliderFillTransparency = 0.06,
		SliderEdge = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(29, 29, 31),
		TextSecondary = Color3.fromRGB(96, 96, 102),
		TextMuted = Color3.fromRGB(134, 134, 140),
		PillPrimaryBg = Color3.fromRGB(40, 40, 44),
		PillPrimaryText = Color3.fromRGB(255, 255, 255),
		KnobColor = Color3.fromRGB(255, 255, 255),
		ScrollBar = Color3.fromRGB(154, 154, 160),
		BackdropDim = Color3.fromRGB(14, 14, 18),
		BackdropDimTrans = 0.82,
		BackdropVignetteTrans = 0.76,
	},
}

local currentName = "MacBookDark"
local currentAccent = "Graphite"
local changedSignal = Signal.new()
local bindings = {}

local function applyAccentOverrides(baseTheme)
	if currentAccent == "Graphite" then
		return baseTheme
	end
	local preset = AccentPresets[currentAccent]
	if not preset then
		return baseTheme
	end
	local merged = table.clone(baseTheme)
	local accentColor = merged.IsLight and preset.Light or preset.Dark
	merged.Accent = accentColor
	merged.ToggleOnBg = accentColor
	merged.CheckboxCheckedBg = accentColor
	merged.SidebarActiveBg = accentColor
	merged.SidebarActiveTrans = 0.14
	merged.SidebarActiveText = Color3.fromRGB(255, 255, 255)
	return merged
end

local function refreshAllBindings()
	local theme = Themes.Get()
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
	changedSignal:Fire(theme, currentName, currentAccent)
end

function Themes.ClearBindings()
	table.clear(bindings)
end

function Themes.Refresh()
	refreshAllBindings()
end

function Themes.Get(name)
	local base = Definitions[name or currentName] or Definitions.MacBookDark
	return applyAccentOverrides(base)
end

function Themes.GetCurrentName()
	return currentName
end

function Themes.GetThemeNames()
	return { "MacBookDark", "MacBookBlack", "MacBookGrey", "MacBookWhite" }
end

function Themes.GetAccentName()
	return currentAccent
end

function Themes.GetAccentNames()
	return table.clone(AccentOrder)
end

function Themes.GetAccentColor(accentName, isLight)
	local preset = AccentPresets[accentName] or AccentPresets.Graphite
	if isLight == nil then
		return preset.Dot
	end
	return isLight and preset.Light or preset.Dark
end

function Themes.Bind(instance, propMap)
	if typeof(instance) ~= "Instance" or type(propMap) ~= "table" then
		return
	end
	local merged = bindings[instance]
	if type(merged) ~= "table" then
		merged = {}
		bindings[instance] = merged
	end
	for prop, tokenOrFn in pairs(propMap) do
		merged[prop] = tokenOrFn
	end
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
	refreshAllBindings()
	return true
end

function Themes.SetAccent(accentName)
	if not AccentPresets[accentName] then
		return false
	end
	currentAccent = accentName
	refreshAllBindings()
	return true
end

function Themes.OnChanged(fn)
	return changedSignal:Connect(fn)
end

return Themes
