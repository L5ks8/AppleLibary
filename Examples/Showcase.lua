--!nocheck
-- Examples/Showcase.lua: Complete Apple Glassy UI showcase demonstrating every control & variant

local Library = getgenv and getgenv().__APPLE_GLASS_LIB__ or _G.__APPLE_GLASS_LIB__
assert(Library, "AppleGlassUI library not loaded")

local Window = Library:CreateWindow({
	Title = "Apple Glass UI",
	Subtitle = "macOS & visionOS Frosted Showcase",
	Theme = "AppleGlassDark",
	GlassQuality = "High",
	Width = 840,
	Height = 530,
	FooterButtonText = "Cycle Theme",
})

local ControlsTab = Window:AddTab({
	Title = "Controls",
	Subtitle = "Buttons, Toggles, Checkboxes & Tall Glass Sliders",
})

local ButtonsSection = ControlsTab:AddSection({
	Title = "Apple Glass Buttons",
	AccentToken = "Accent",
})

ButtonsSection:AddButton({
	Title = "Primary Action Pill",
	Description = "Crisp white pill CTA inspired by Apple glass panels",
	Style = "Primary",
	Callback = function()
		Library:Notify({
			Title = "Primary Action",
			Content = "Primary white pill button triggered.",
			Type = "Success",
			Duration = 3,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Accent Glass Action",
	Description = "Translucent sky-blue tinted confirmation button",
	Style = "Accent",
	Callback = function()
		Library:Notify({
			Title = "Accent Action",
			Content = "Accent button activated.",
			Type = "Info",
			Duration = 2.5,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Secondary Control",
	Style = "Secondary",
	Callback = function()
		Library:Notify({
			Title = "Secondary Control",
			Content = "Secondary frosted glass button clicked.",
			Type = "Info",
			Duration = 2,
		})
	end,
})

ButtonsSection:AddButton({
	Title = "Destructive Reset",
	Style = "Destructive",
	Callback = function()
		Library:Notify({
			Title = "Reset Action",
			Content = "Destructive style button pressed.",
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
	Title = "iOS Pill Switch",
	Description = "Smooth spring-animated Apple toggle switch",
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
	Title = "Specular 1px Rim Lighting",
	Description = "Rounded Apple glass checkbox with crisp checkmark",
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
	Subtitle = "Tall Apple Control Center Capsule Bars (No Thin Lines)",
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
	Height = 38,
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
	Height = 36,
})

SlidersSection:AddSlider("WalkSpeedBoost", {
	Title = "Control Center Intensity",
	Min = 16,
	Max = 250,
	Default = 90,
	Rounding = 0,
	Suffix = " px",
	Height = 40,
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
	Description = "Spacious header + tall popover rows",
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

ThemeSection:AddParagraph({
	Title = "Apple Glass UI Info",
	Content = "Drag window by the top bar, drag chunky 36px+ capsule sliders freely, or toggle visibility anytime with RightControl.",
})

Library:Notify({
	Title = "Apple Glass UI Ready",
	Content = "All controls, tall capsule sliders & dropdown variants loaded.",
	Type = "Success",
	Duration = 4,
})
