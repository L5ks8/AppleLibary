--!nocheck
-- Examples/Showcase.lua: Monochrome MacBook Frosted Glass Showcase (Black, Dark Grey, Light Grey, White)

local Library = getgenv and getgenv().__APPLE_GLASS_LIB__ or _G.__APPLE_GLASS_LIB__
assert(Library, "AppleGlassUI library not loaded")

local Window = Library:CreateWindow({
	Title = "MacBook Glass UI",
	Subtitle = "Monochrome macOS Frosted System",
	Theme = "MacBookDark",
	GlassQuality = "High",
	WorldBlur = false,
	Width = 860,
	Height = 540,
	FooterButtonText = "Cycle Theme",
})

local ControlsTab = Window:AddTab({
	Title = "Controls",
	Subtitle = "Monochrome Pill Buttons, Toggles & Checkboxes",
})

local ButtonsSection = ControlsTab:AddSection({
	Title = "MacBook Glass Buttons",
})

ButtonsSection:AddButton({
	Title = "Primary Action Pill",
	Style = "Primary",
	FullWidth = true,
	Callback = function()
		Library:Notify({
			Title = "Primary Action",
			Content = "Monochrome MacBook primary pill triggered.",
			Duration = 3,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Frosted Accent Pill",
	Style = "Accent",
	FullWidth = true,
	Callback = function()
		Library:Notify({
			Title = "Accent Pill",
			Content = "Brushed graphite glass pill pressed.",
			Duration = 2.5,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Sync Preset Configuration",
	Description = "Settings-row layout with trailing frosted capsule pill",
	Style = "Secondary",
	ActionText = "Sync",
	Callback = function()
		Library:Notify({
			Title = "Synced",
			Content = "Preset configuration refreshed.",
			Duration = 2,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Reset Settings",
	Description = "Restore active monochrome MacBook tokens to defaults",
	Style = "Destructive",
	ActionText = "Reset",
	Callback = function()
		Library:Notify({
			Title = "Reset Action",
			Content = "Monochrome outlined reset triggered.",
			Duration = 2.5,
		})
	end,
})

local SwitchesSection = ControlsTab:AddSection({
	Title = "Toggles & Checkboxes",
})

SwitchesSection:AddToggle("GlassAutoSync", {
	Title = "Monochrome Pill Switch",
	Description = "MacBook white/charcoal track with smooth spring thumb",
	Default = true,
	Callback = function(v)
		print("[Showcase] GlassAutoSync =", v)
	end,
})

SwitchesSection:AddToggle("CompactModeToggle", {
	Title = "Vibrancy Boost",
	Default = false,
})

SwitchesSection:AddCheckbox("SpecularBordersCheck", {
	Title = "Specular 1px Rim Lighting",
	Description = "Pure-geometry monochrome checkmark with spring bounce",
	Default = true,
	Callback = function(v)
		print("[Showcase] SpecularBordersCheck =", v)
	end,
})

SwitchesSection:AddCheckbox("AutoSavePresetCheck", {
	Title = "Remember Active Theme",
	Default = false,
})

-- Tab 2: Tall Chunky Control Center Monochrome Sliders
local SlidersTab = Window:AddTab({
	Title = "Sliders",
	Subtitle = "Control Center Monochrome Frosted Capsule Bars",
})

local SlidersSection = SlidersTab:AddSection({
	Title = "Control Center Glass Sliders",
})

SlidersSection:AddSlider("MasterOpacity", {
	Title = "Window Transparency & Frost",
	Min = 0,
	Max = 100,
	Default = 72,
	Rounding = 0,
	Suffix = "%",
	Height = 40,
	Callback = function(v)
		print("[Showcase] MasterOpacity =", v)
	end,
})

SlidersSection:AddSlider("SpringTension", {
	Title = "Motion Spring Stiffness",
	Min = 10,
	Max = 120,
	Default = 68,
	Rounding = 1,
	Suffix = " hz",
	Height = 38,
})

SlidersSection:AddSlider("WalkSpeedBoost", {
	Title = "Control Center Intensity",
	Min = 16,
	Max = 250,
	Default = 140,
	Rounding = 0,
	Suffix = " px",
	Height = 42,
})

-- Tab 3: All Dropdown Variants
local DropdownsTab = Window:AddTab({
	Title = "Dropdowns",
	Subtitle = "Small, Big, Searchable & Multi-Select Glass Popovers",
})

local SmallDropdownSec = DropdownsTab:AddSection({
	Title = "Small Dropdowns",
})

SmallDropdownSec:AddSmallDropdown("SmallNoSearch", {
	Title = "Small Dropdown (No Search)",
	Searchable = false,
	Values = { "Preset Alpha", "Preset Beta", "Preset Gamma", "Preset Delta" },
	Default = "Preset Alpha",
	Callback = function(v)
		print("[Showcase] SmallNoSearch =", v)
	end,
})

SmallDropdownSec:AddSmallDropdown("SmallWithSearch", {
	Title = "Small Dropdown (Searchbar)",
	Searchable = true,
	Values = { "San Francisco", "Cupertino", "Berlin", "Munich", "Tokyo", "Zurich", "Vienna", "London" },
	Default = "Berlin",
	Callback = function(v)
		print("[Showcase] SmallWithSearch =", v)
	end,
})

local BigDropdownSec = DropdownsTab:AddSection({
	Title = "Big & Multi-Select Dropdowns",
})

BigDropdownSec:AddBigDropdown("BigNoSearch", {
	Title = "Big Dropdown (No Search)",
	Description = "Spacious header + tall frosted popover rows",
	Searchable = false,
	Values = { "High Performance", "Balanced Glass", "Battery Saver", "Ultra Frosted" },
	Default = "Balanced Glass",
	Callback = function(v)
		print("[Showcase] BigNoSearch =", v)
	end,
})

BigDropdownSec:AddBigDropdown("BigWithSearch", {
	Title = "Big Dropdown (With Searchbar)",
	Description = "Live search filtering across large lists",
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
	Callback = function(v)
		print("[Showcase] BigWithSearch =", v)
	end,
})

BigDropdownSec:AddMultiDropdown("MultiNoSearch", {
	Title = "Multi-Select (No Searchbar)",
	Description = "Pick multiple simultaneous filters",
	Size = "Big",
	Searchable = false,
	Values = { "Aura", "Instinct", "Race V4", "Auto Dash", "Air Jump" },
	Default = { "Aura", "Race V4" },
	Callback = function(list)
		print("[Showcase] MultiNoSearch count =", #list)
	end,
})

BigDropdownSec:AddMultiDropdown("MultiWithSearch", {
	Title = "Multi-Select (With Searchbar)",
	Description = "Searchable multi-checkbox popover",
	Size = "Big",
	Searchable = true,
	Values = { "Saber", "Dark Blade", "Cursed Dual Katana", "True Triple Katana", "Shark Anchor", "Soul Guitar", "Dragonheart" },
	Default = { "Dark Blade", "Shark Anchor" },
	Callback = function(list)
		print("[Showcase] MultiWithSearch count =", #list)
	end,
})

-- Tab 4: Themes & Glass Quality
local AppearanceTab = Window:AddTab({
	Title = "Appearance",
	Subtitle = "MacBook Monochrome Themes (Dark, Black, Grey, White)",
})

local ThemeSection = AppearanceTab:AddSection({
	Title = "Theme & Quality",
})

ThemeSection:AddDropdown("ActiveThemePicker", {
	Title = "MacBook Theme Preset",
	Size = "Big",
	Searchable = false,
	Values = Library.Themes.GetThemeNames(),
	Default = Library.Themes.GetCurrentName(),
	Callback = function(themeName)
		Library:SetTheme(themeName)
	end,
})

ThemeSection:AddSmallDropdown("GlassQualityPicker", {
	Title = "Glass Quality",
	Searchable = false,
	Values = { "High", "Medium", "Low", "Off" },
	Default = "High",
	Callback = function(q)
		Library:SetGlassQuality(q)
	end,
})

ThemeSection:AddToggle("WorldBlurToggle", {
	Title = "Background 3D World Blur",
	Description = "Optional Lighting BlurEffect behind window (Off by default)",
	Default = false,
	Callback = function(v)
		Library:SetWorldBlur(v)
	end,
})

ThemeSection:AddParagraph({
	Title = "MacBook Glass UI",
	Content = "Pure monochrome macOS glass: MacBookDark, MacBookBlack, MacBookGrey & MacBookWhite. Drag window by header or sidebar dots, toggle anytime with RightControl.",
})

Library:Notify({
	Title = "MacBook Glass UI Ready",
	Content = "Pure monochrome frosted glass theme active (MacBookDark).",
	Duration = 4,
})
