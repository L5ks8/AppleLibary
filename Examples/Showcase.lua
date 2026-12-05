--!nocheck
-- Examples/Showcase.lua: 1:1 Native macOS System Settings Showcase

local Library = getgenv and getgenv().__APPLE_GLASS_LIB__ or _G.__APPLE_GLASS_LIB__
assert(Library, "AppleGlassUI library not loaded")

local Window = Library:CreateWindow({
	Title = "System Settings",
	Theme = "MacBookDark",
	GlassQuality = "High",
	WorldBlur = true,
	Width = 740,
	Height = 500,
})

local GeneralTab = Window:AddTab({
	Title = "General",
})

local ActionsGroup = GeneralTab:AddSection({
	Title = "Actions & Profiles",
})

ActionsGroup:AddButton({
	Title = "Primary Action",
	Description = "Confirm and apply current settings",
	Style = "Primary",
	ActionText = "Apply",
	Callback = function()
		Library:Notify({
			Title = "General",
			Content = "Settings applied.",
			Duration = 6,
		})
	end,
})

ActionsGroup:AddButton({
	Title = "Sync Configuration",
	Description = "Reload saved configuration values",
	Style = "Secondary",
	ActionText = "Sync...",
	Callback = function()
		Library:Notify({
			Title = "Configuration",
			Content = "Presets synced.",
			Duration = 2,
		})
	end,
})

ActionsGroup:AddButton({
	Title = "Reset All Settings",
	Style = "Destructive",
	ActionText = "Reset...",
	Callback = function()
		Library:Notify({
			Title = "Reset",
			Content = "Defaults restored.",
			Duration = 2.5,
		})
	end,
})

local TogglesGroup = GeneralTab:AddSection({
	Title = "Options",
})

TogglesGroup:AddToggle("AutoSync", {
	Title = "Automatic Sync",
	Description = "Keep settings synchronized across sessions",
	Default = true,
	Callback = function(v)
		print("[macOS UI] AutoSync =", v)
	end,
})

TogglesGroup:AddToggle("BackgroundAssist", {
	Title = "Background Vibrancy",
	Default = false,
})

TogglesGroup:AddCheckbox("ShowBorders", {
	Title = "Show Subtle Hairline Borders",
	Default = true,
})

TogglesGroup:AddCheckbox("RememberTab", {
	Title = "Remember Last Opened Section",
	Default = false,
})

-- Tab 2: Control Center Sliders
local SlidersTab = Window:AddTab({
	Title = "Control Center",
})

local SlidersGroup = SlidersTab:AddSection({
	Title = "Sound & Display",
})

SlidersGroup:AddSlider("MasterOpacity", {
	Title = "Display Brightness",
	Min = 0,
	Max = 100,
	Default = 72,
	Rounding = 0,
	Suffix = "%",
	Height = 26,
	Callback = function(v)
		print("[macOS UI] MasterOpacity =", v)
	end,
})

SlidersGroup:AddSlider("SpringTension", {
	Title = "Motion Response",
	Min = 10,
	Max = 120,
	Default = 68,
	Rounding = 1,
	Suffix = " hz",
	Height = 26,
})

SlidersGroup:AddSlider("WalkSpeedBoost", {
	Title = "Tracking Speed",
	Min = 16,
	Max = 250,
	Default = 140,
	Rounding = 0,
	Suffix = " px",
	Height = 28,
})

-- Tab 3: Dropdowns (Small, Big, Searchable, Multi-Select)
local DropdownsTab = Window:AddTab({
	Title = "Dropdowns",
})

local PopUpGroup = DropdownsTab:AddSection({
	Title = "Pop-up Menus",
})

PopUpGroup:AddSmallDropdown("SmallNoSearch", {
	Title = "Small Menu (No Search)",
	Searchable = false,
	Values = { "Preset Alpha", "Preset Beta", "Preset Gamma", "Preset Delta" },
	Default = "Preset Alpha",
})

PopUpGroup:AddSmallDropdown("SmallWithSearch", {
	Title = "Small Menu (Search)",
	Searchable = true,
	Values = { "San Francisco", "Cupertino", "Berlin", "Munich", "Tokyo", "Zurich", "Vienna", "London" },
	Default = "Berlin",
})

local BigPopUpGroup = DropdownsTab:AddSection({
	Title = "Extended & Multi-Select",
})

BigPopUpGroup:AddBigDropdown("BigNoSearch", {
	Title = "Big Menu (No Search)",
	Description = "Wider trigger with taller menu items",
	Searchable = false,
	Values = { "High Performance", "Balanced", "Low Power", "Minimal" },
	Default = "Balanced",
})

BigPopUpGroup:AddBigDropdown("BigWithSearch", {
	Title = "Big Menu (With Search)",
	Description = "Searchable macOS NSMenu popover",
	Searchable = true,
	Values = {
		"Sea Beast Hunter",
		"Leviathan Radar",
		"Mirage Island Scanner",
		"Kitsune Shrine",
		"Darkblade V3 Helper",
		"Terrorshark Evade",
		"Prehistoric Volcano",
	},
	Default = "Leviathan Radar",
})

BigPopUpGroup:AddMultiDropdown("MultiNoSearch", {
	Title = "Multi-Select (No Search)",
	Description = "Toggle multiple active options",
	Size = "Big",
	Searchable = false,
	Values = { "Aura", "Instinct", "Race V4", "Auto Dash", "Air Jump" },
	Default = { "Aura", "Race V4" },
})

BigPopUpGroup:AddMultiDropdown("MultiWithSearch", {
	Title = "Multi-Select (Search)",
	Description = "Searchable multi-checkbox popover",
	Size = "Big",
	Searchable = true,
	Values = { "Saber", "Dark Blade", "Cursed Dual Katana", "True Triple Katana", "Shark Anchor", "Soul Guitar", "Dragonheart" },
	Default = { "Dark Blade", "Shark Anchor" },
})

-- Tab 4: Appearance
local AppearanceTab = Window:AddTab({
	Title = "Appearance",
})

local ThemeGroup = AppearanceTab:AddSection({
	Title = "Appearance",
})

ThemeGroup:AddDropdown("ActiveThemePicker", {
	Title = "Theme",
	Size = "Big",
	Searchable = false,
	Values = Library.Themes.GetThemeNames(),
	Default = Library.Themes.GetCurrentName(),
	Callback = function(themeName)
		Library:SetTheme(themeName)
	end,
})

ThemeGroup:AddAccentPicker("AccentColor", {
	Title = "Accent Color",
	Default = "Graphite",
})

ThemeGroup:AddSmallDropdown("GlassQualityPicker", {
	Title = "Glass Quality",
	Searchable = false,
	Values = { "High", "Medium", "Low", "Off" },
	Default = "High",
	Callback = function(q)
		Library:SetGlassQuality(q)
	end,
})

ThemeGroup:AddToggle("WorldBlurToggle", {
	Title = "Background Blur",
	Description = "Frosted world blur, only while Glass Quality is not Off",
	Default = true,
	Callback = function(v)
		Library:SetWorldBlur(v)
	end,
})

ThemeGroup:AddSlider("WindowTransparency", {
	Title = "Window Transparency",
	Min = 0,
	Max = 90,
	Default = 16,
	Rounding = 0,
	Suffix = "%",
	Height = 26,
	Callback = function(v)
		Library:SetWindowTransparency(v / 100)
	end,
})

ThemeGroup:AddToggle("BackgroundDimToggle", {
	Title = "Background Dimming",
	Description = "Darken the game around the window (vignette)",
	Default = false,
	Callback = function(v)
		Library:SetBackgroundDim(v)
	end,
})

ThemeGroup:AddParagraph({
	Title = "About System Settings UI",
	Content = "1:1 macOS GroupedFormStyle monochrome interface (MacBookDark, MacBookBlack, MacBookGrey, MacBookWhite). Use the traffic lights top-left or RightControl to toggle.",
})

Library:Notify({
	Title = "System Settings",
	Content = "Ready. Pick an Accent Color (Green, Blue, etc.) inside Appearance.",
	Duration = 6,
})
