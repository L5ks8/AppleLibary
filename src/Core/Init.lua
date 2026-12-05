--!nocheck
-- Core/Init.lua: Main public entry point for the Apple Glassy UI Library

local Runtime = require("Core/Runtime")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Pointer = require("Utils/Pointer")
local Notification = require("Components/Notification")
local Window = require("Components/Window")

local AppleGlassUI = {
	Version = "2.0.0",
	Options = {},
	Themes = Themes,
	Runtime = Runtime,
	Pointer = Pointer,
}

function AppleGlassUI:CreateWindow(cfg)
	Runtime.StartNewSession()
	-- Hot-reload: drop any blur a previous session left behind, and make sure THIS session's
	-- blur + guard are torn down by the next reload (each bundle run has its own module state).
	GlassSurface.DestroyBackdropBlur()
	Runtime.RegisterCleanupCallback(GlassSurface.DestroyBackdropBlur)
	table.clear(self.Options)
	Themes.ClearBindings()

	if cfg and cfg.Theme then
		Themes.SetTheme(cfg.Theme)
	end
	if cfg and cfg.Accent then
		Themes.SetAccent(cfg.Accent)
	end
	if cfg and cfg.GlassQuality then
		GlassSurface.SetQuality(cfg.GlassQuality)
	end
	if cfg and cfg.WorldBlur ~= nil then
		GlassSurface.SetWorldBlur(cfg.WorldBlur)
	else
		GlassSurface.SetWorldBlur(true)
	end
	-- Opt-in dim/vignette (never darken the screen unasked) + optional window transparency override
	GlassSurface.SetBackgroundDim(cfg ~= nil and cfg.BackgroundDim == true)
	GlassSurface.SetWindowTransparency(cfg and cfg.WindowTransparency or nil)

	local win = Window.New(self, cfg)
	return win
end

function AppleGlassUI:Notify(cfg)
	return Notification.Notify(cfg)
end

function AppleGlassUI:LiveActivity(cfg)
	return Notification.LiveActivity(cfg)
end

function AppleGlassUI:Snippet(cfg)
	return Notification.Snippet(cfg)
end

function AppleGlassUI:SetTheme(name)
	return Themes.SetTheme(name)
end

function AppleGlassUI:SetAccent(accentName)
	return Themes.SetAccent(accentName)
end

function AppleGlassUI:SetGlassQuality(level)
	GlassSurface.SetQuality(level)
end

function AppleGlassUI:SetWorldBlur(enabled)
	GlassSurface.SetWorldBlur(enabled)
end

function AppleGlassUI:SetBackgroundDim(enabled)
	GlassSurface.SetBackgroundDim(enabled)
end

-- value: 0 (opaque) .. 0.9 (most see-through), or nil to restore the theme default
function AppleGlassUI:SetWindowTransparency(value)
	GlassSurface.SetWindowTransparency(value)
end

function AppleGlassUI:SetPointersEnabled(enabled)
	Pointer.SetEnabled(enabled)
end

function AppleGlassUI:GetWindowTransparency()
	return GlassSurface.GetWindowTransparency()
end

function AppleGlassUI:Unload()
	GlassSurface.DestroyBackdropBlur()
	Runtime.Unload()
	Themes.ClearBindings()
	table.clear(self.Options)
end

return AppleGlassUI
