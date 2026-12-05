--!nocheck
-- Core/Init.lua: Main public entry point for the Apple Glassy UI Library

local Runtime = require("Core/Runtime")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Notification = require("Components/Notification")
local Window = require("Components/Window")

local AppleGlassUI = {
	Version = "2.0.0",
	Options = {},
	Themes = Themes,
	Runtime = Runtime,
}

function AppleGlassUI:CreateWindow(cfg)
	Runtime.StartNewSession()
	table.clear(self.Options)
	Themes.ClearBindings()

	if cfg and cfg.Theme then
		Themes.SetTheme(cfg.Theme)
	end
	if cfg and cfg.GlassQuality then
		GlassSurface.SetQuality(cfg.GlassQuality)
	end
	if cfg and cfg.WorldBlur ~= nil then
		GlassSurface.SetWorldBlur(cfg.WorldBlur)
	else
		GlassSurface.SetWorldBlur(false)
	end

	local win = Window.New(self, cfg)
	return win
end

function AppleGlassUI:Notify(cfg)
	return Notification.Notify(cfg)
end

function AppleGlassUI:SetTheme(name)
	return Themes.SetTheme(name)
end

function AppleGlassUI:SetGlassQuality(level)
	GlassSurface.SetQuality(level)
end

function AppleGlassUI:SetWorldBlur(enabled)
	GlassSurface.SetWorldBlur(enabled)
end

function AppleGlassUI:Unload()
	GlassSurface.DestroyBackdropBlur()
	Runtime.Unload()
	Themes.ClearBindings()
	table.clear(self.Options)
end

return AppleGlassUI
