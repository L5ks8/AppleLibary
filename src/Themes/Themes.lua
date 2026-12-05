--!nocheck
-- Themes/Themes.lua: Native macOS Sonoma/Sequoia System Settings Themes + Accent Color System

local Signal = require("Core/Signal")

local Themes = {}

local AccentPresets = {
	Blue = { Name = "Blue", Dark = Color3.fromRGB(10, 132, 255), Light = Color3.fromRGB(0, 122, 255), Dot = Color3.fromRGB(10, 132, 255) },
}

local AccentOrder = { "Blue" }

local Definitions = {
	MacBookDark = require("Themes/MacBookDark"),
	MacBookBlack = require("Themes/MacBookBlack"),
	MacBookGrey = require("Themes/MacBookGrey"),
	MacBookWhite = require("Themes/MacBookWhite"),
}

local currentName = "MacBookDark"
local currentAccent = "Blue"
local changedSignal = Signal.new()
local bindings = {}

local function applyAccentOverrides(baseTheme)
	-- Pure monochrome UI across every surface and control; only toggles carry macOS Blue
	return baseTheme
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
	local preset = AccentPresets[accentName] or AccentPresets.Blue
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
