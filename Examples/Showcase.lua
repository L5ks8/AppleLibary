--!nocheck
-- Examples/Showcase.lua: Complete Apple iOS 26 Liquid Glass showcase (overlap-free, all controls & dropdowns)

local Library = getgenv and getgenv().__APPLE_GLASS_LIB__ or _G.__APPLE_GLASS_LIB__
assert(Library, "AppleGlassUI library not loaded")

local Window = Library:CreateWindow({
	Title = "Apple Glass UI",
	Subtitle = "macOS & iOS 26 Liquid Glass",
	Theme = "AppleGlassDark",
	GlassQuality = "High",
	WorldBlur = false,
	Width = 860,
	Height = 540,
	FooterButtonText = "Cycle Theme",
})

local ControlsTab = Window:AddTab({
	Title = "Controls",
	Subtitle = "iOS 26 Pill Buttons, Toggles & Checkboxes",
})

local ButtonsSection = ControlsTab:AddSection({
	Title = "Apple iOS 26 Buttons",
	AccentToken = "Accent",
})

ButtonsSection:AddButton({
	Title = "Primary Action Pill",
	Style = "Primary",
	FullWidth = true,
	Callback = function()
		Library:Notify({
			Title = "Primary Action",
			Content = "Crisp white iOS pill button triggered.",
			Type = "Success",
			Duration = 3,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Accent Liquid Glass CTA",
	Style = "Accent",
	FullWidth = true,
	Callback = function()
		Library:Notify({
			Title = "Accent Action",
			Content = "System Blue Liquid Glass CTA pressed.",
			Type = "Info",
			Duration = 2.5,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Sync Preset Configuration",
	Description = "Settings-row layout with trailing capsule action pill",
	Style = "Secondary",
	ActionText = "Sync",
	Callback = function()
		Library:Notify({
			Title = "Synced",
			Content = "Preset configuration refreshed.",
			Type = "Info",
			Duration = 2,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Destructive Reset",
	Description = "Reset active UI tokens back to defaults",
	Style = "Destructive",
	ActionText = "Reset",
	Callback = function()
		Library:Notify({
			Title = "Reset Action",
			Content = "Destructive capsule triggered.",
			Type = "Warning",
			Duration = 2.5,
		})
	end,
})

local SwitchesSection = ControlsTab:AddSection({
	Title = "Toggles & Checkboxes",
	AccentToken = "Success",
})

SwitchesSection:AddToggle("GlassAutoSync", {
	Title = "iOS 26 Elongated Pill Switch",
	Description = "Vibrant Apple Green track with elongated glass thumb",
	Default = true,
	Callback = function(v)
		print("[Showcase] GlassAutoSync =", v)
	end,
})

SwitchesSection:AddToggle("CompactModeToggle", {
	Title = "Background Acrylic Boost",
	Default = false,
})

SwitchesSection:AddCheckbox("SpecularBordersCheck", {
	Title = "Diagonal Specular Rim Lighting",
	Description = "Pure-geometry checkmark with spring bounce",
	Default = true,
	Callback = function(v)
		print("[Showcase] SpecularBordersCheck =", v)
	end,
})

SwitchesSection:AddCheckbox("AutoSavePresetCheck", {
	Title = "Remember Active Theme",
	Default = false,
})

-- Tab 2: Tall Chunky Apple Control Center Sliders
local SlidersTab = Window:AddTab({
	Title = "Sliders",
	Subtitle = "Tall Control Center Liquid Glass Capsule Bars",
})

local SlidersSection = SlidersTab:AddSection({
	Title = "Chunky Liquid Glass Bar Sliders",
	AccentToken = "Purple",
})

SlidersSection:AddSlider("MasterOpacity", {
	Title = "Glass Blur & Opacity",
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
	AccentToken = "Accent",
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
	AccentToken = "Success",
})

BigDropdownSec:AddBigDropdown("BigNoSearch", {
	Title = "Big Dropdown (No Search)",
	Description = "Spacious header + tall iOS 26 popover rows",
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
	Subtitle = "Live Apple Theme Presets & Backdrop Glass Engine",
})

local ThemeSection = AppearanceTab:AddSection({
	Title = "Theme & Quality",
	AccentToken = "Warning",
})

ThemeSection:AddDropdown("ActiveThemePicker", {
	Title = "Glass Theme Preset",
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
	Title = "Apple iOS 26 Liquid Glass",
	Content = "Drag window by header or sidebar dots, slide chunky 40px capsule bars smoothly, search tabs directly in the sidebar, and toggle UI with RightControl.",
})

Library:Notify({
	Title = "Apple Glass UI v2",
	Content = "iOS 26 Liquid Glass overhaul loaded with zero overlap.",
	Type = "Success",
	Duration = 4,
})
