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
	Title = "Quick Action",
	Description = "Button row with inline hotkey trigger (G)",
	Style = "Secondary",
	ActionText = "Trigger",
	Keybind = Enum.KeyCode.G,
	Callback = function()
		Library:Notify({
			Title = "Quick Action",
			Content = "Triggered via button or [G] hotkey.",
			Duration = 2,
		})
	end,
})

ActionsGroup:AddButton({
	Title = "Teleport to Player",
	Description = "Combined inline Input + PushButton row",
	Style = "Secondary",
	ActionText = "Go",
	Input = {
		Placeholder = "Player...",
		Width = 104,
	},
	Callback = function(targetName)
		Library:Notify({
			Title = "Teleport",
			Content = "Target: " .. (targetName ~= "" and targetName or "(none)"),
			Duration = 2.5,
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
	Description = "Opens a macOS destructive confirmation sheet",
	Style = "Destructive",
	ActionText = "Reset...",
	Callback = function()
		Window:Dialog({
			Title = "Reset All Settings?",
			Content = "This restores every toggle, stepper, and hotkey back to its factory defaults. This cannot be undone.",
			ConfirmText = "Reset Settings",
			CancelText = "Cancel",
			Style = "Destructive",
			OnConfirm = function()
				Library:Notify({
					Title = "Reset",
					Content = "Defaults restored.",
					Duration = 2.5,
				})
			end,
		})
	end,
})

local TogglesGroup = GeneralTab:AddSection({
	Title = "Options",
})

TogglesGroup:AddToggle("AutoSync", {
	Title = "Automatic Sync",
	Description = "Press [F] or click to toggle on/off",
	Default = true,
	Keybind = Enum.KeyCode.F,
	Callback = function(v)
		print("[macOS UI] AutoSync =", v)
	end,
})

TogglesGroup:AddToggle("CustomSpeedToggle", {
	Title = "Custom Speed",
	Description = "Toggle paired with numeric inline input",
	Default = false,
	Input = {
		Default = "50",
		Placeholder = "0",
		NumericOnly = true,
		Width = 62,
	},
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

local NotifGroup = GeneralTab:AddSection({
	Title = "Notifications, Snippets & Live Activities",
})

NotifGroup:AddButton({
	Title = "Actionable Notification",
	Description = "macOS Banner with direct action & page navigation buttons",
	Style = "Secondary",
	ActionText = "Send",
	Callback = function()
		Window:Notify({
			Title = "Display Profile Updated",
			Subtitle = "Control Center",
			Content = "Brightness and Scale Steps are ready to review.",
			Icon = "Info",
			Duration = 6,
			Buttons = {
				{
					Title = "Open Control Center",
					Style = "Primary",
					Navigate = "MasterOpacity",
				},
				{
					Title = "Dismiss",
					Style = "Default",
				},
			},
		})
	end,
})

NotifGroup:AddButton({
	Title = "Start Speed Boost (Requires Toggle)",
	Description = "Checks CustomSpeedToggle; sends Requirement Snippet with Enable & Go-to-Setting buttons",
	Style = "Primary",
	ActionText = "Run",
	Callback = function()
		local ok = Window:RequireSetting({
			Flag = "CustomSpeedToggle",
			Title = "Custom Speed Required",
			Content = "Turn on Custom Speed before starting the speed boost.",
			EnableText = "Enable & Start",
			NavigateText = "Show Setting",
			KeepOpenOnEnable = true,
			OnEnabled = function()
				Window:LiveActivity({
					Id = "SpeedBoostActivity",
					Title = "Speed Boost Active",
					Subtitle = "General",
					Content = "Running at configured speed limit.",
					Progress = 1,
					Duration = 3.5,
				})
			end,
		})
		if ok then
			Window:Notify({
				Title = "Speed Boost Started",
				Content = "Custom Speed is enabled and active.",
				Icon = "Check",
				Duration = 2.5,
			})
		end
	end,
})

local demoActivitySeq = 0
NotifGroup:AddButton({
	Title = "Live Activity (Timer & Progress)",
	Description = "Persistent Apple Live Activity with live timer, progress bar & controls",
	Style = "Secondary",
	ActionText = "Start",
	Callback = function()
		demoActivitySeq += 1
		local seq = demoActivitySeq
		local paused = false
		local act
		act = Window:LiveActivity({
			Id = "DemoLiveHunt",
			Title = "Sea Beast Radar",
			Subtitle = "Live Activity",
			Content = "Scanning ocean sectors for spawns...",
			Icon = "Activity",
			Progress = 0.15,
			ProgressLeft = "Sector 1 / 4",
			ProgressRight = "15%",
			Timer = true,
			Buttons = {
				{
					Title = "Pause",
					Style = "Default",
					KeepOpen = true,
					Callback = function(_, btn)
						paused = not paused
						btn.Text = paused and "Resume" or "Pause"
						act:Update({
							Content = paused and "Radar paused." or "Scanning ocean sectors for spawns...",
						})
					end,
				},
				{
					Title = "Open Pickers",
					Style = "Primary",
					KeepOpen = true,
					Navigate = "MultiColOptionsToggle",
				},
			},
		})
		task.spawn(function()
			local pct = 0.15
			for step = 2, 4 do
				task.wait(1.3)
				if seq ~= demoActivitySeq or act._dismissed then
					return
				end
				while paused and seq == demoActivitySeq and not act._dismissed do
					task.wait(0.2)
				end
				if seq ~= demoActivitySeq or act._dismissed then
					return
				end
				pct = step * 0.25
				act:Update({
					Progress = pct,
					ProgressLeft = string.format("Sector %d / 4", step),
					ProgressRight = string.format("%d%%", math.round(pct * 100)),
				})
			end
			task.wait(1.0)
			if seq == demoActivitySeq and not act._dismissed then
				act:End({
					Title = "Scan Complete",
					Content = "4/4 ocean sectors scanned.",
					Progress = 1,
					ProgressLeft = "Complete",
					ProgressRight = "100%",
					Buttons = {
						{ Title = "View Preset", Style = "Primary", Navigate = "MultiColOptionsToggle" },
						{ Title = "Done", Style = "Default" },
					},
					Duration = 4,
				})
			end
		end)
	end,
})

NotifGroup:AddButton({
	Title = "Interactive Snippet (Confirmation)",
	Description = "Apple Snippet card with confirmation & navigation buttons",
	Style = "Secondary",
	ActionText = "Preview",
	Callback = function()
		Window:Snippet({
			Id = "DemoSnippetConfirm",
			Title = "Switch Profile Preset",
			Subtitle = "Inputs & Pickers",
			Content = "Confirm switching active preset or inspect controls directly.",
			Icon = "Info",
			Duration = 8,
			Buttons = {
				{
					Title = "Confirm",
					Style = "Primary",
					KeepOpen = true,
					Callback = function(n)
						n:Update({
							Icon = "Check",
							Content = "Preset applied successfully.",
							Duration = 2.2,
							Buttons = { { Title = "Done", Style = "Default" } },
						})
					end,
				},
				{
					Title = "Open Pickers",
					Style = "Default",
					Navigate = "Inputs & Pickers",
				},
			},
		})
	end,
})

-- Tab 2: Control Center Sliders
local SlidersTab = Window:AddTab({
	Title = "Control Center",
})

local SlidersGroup = SlidersTab:AddSection({
	Title = "Linear Sliders (macOS)",
})

local SlidersSplit = SlidersGroup:AddSplit(2)

SlidersSplit.Left:AddSlider("MasterOpacity", {
	Title = "Brightness",
	Style = "Linear",
	TickMarks = false,
	Min = 0,
	Max = 100,
	Default = 58,
	Rounding = 0,
	Suffix = "%",
	Callback = function(v)
		print("[macOS UI] MasterOpacity =", v)
	end,
})

SlidersSplit.Right:AddSlider("TickedScale", {
	Title = "Scale Steps",
	Style = "Linear",
	TickMarks = true,
	Ticks = 9,
	SnapToTicks = true,
	Min = 0,
	Max = 100,
	Default = 50,
	Rounding = 1,
	Suffix = "%",
})

SlidersGroup:AddSlider("WalkSpeedBoost", {
	Title = "Control Center Capsule",
	Style = "Capsule",
	Min = 16,
	Max = 250,
	Default = 140,
	Rounding = 0,
	Suffix = " px",
	Height = 26,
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

-- Tab 4: Inputs & Pickers (Keybind, Input, Segmented, ColorPicker)
local InputsTab = Window:AddTab({
	Title = "Inputs & Pickers",
})

local InputsGroup = InputsTab:AddSection({
	Title = "Controls & Fields",
})

InputsGroup:AddKeybind("ActivationHotkey", {
	Title = "Activation Hotkey",
	Description = "Left-click to bind, right-click for Toggle/Hold/Always",
	Default = Enum.KeyCode.E,
	Mode = "Toggle",
})

InputsGroup:AddInput("WebhookUrl", {
	Title = "Webhook URL",
	Description = "macOS rounded text field with instant clear button",
	Placeholder = "https://discord.com/...",
})

InputsGroup:AddInput("WalkSpeedLimit", {
	Title = "WalkSpeed Limit",
	Description = "NumericOnly input sanitizing non-numeric characters",
	Default = "65",
	Placeholder = "16",
	NumericOnly = true,
	Width = 96,
})

InputsGroup:AddSegmented("RenderProfile", {
	Title = "Render Profile",
	Description = "Quick pill switcher with spring sliding thumb",
	Values = { "Off", "Low", "Med", "High" },
	Default = "Med",
})

InputsGroup:AddStepper("RetryAttempts", {
	Title = "Max Retries",
	Description = "macOS stepper with press-and-hold repeat",
	Min = 0,
	Max = 10,
	Step = 1,
	Default = 3,
})

InputsGroup:AddStepper("ActionDelay", {
	Title = "Action Delay",
	Description = "Step in fine increments with suffix readout",
	Min = 0.0,
	Max = 5.0,
	Step = 0.5,
	Default = 1.5,
	Suffix = "s",
})

InputsGroup:AddColorPicker("EspHighlightColor", {
	Title = "ESP Highlight Color",
	Description = "macOS color well with HSV canvas, Hue/Opacity & Hex",
	Default = Color3.fromRGB(10, 132, 255),
	Alpha = true,
})

local PickersGroup = InputsTab:AddSection({
	Title = "Apple Pickers (Compact, Inline & Wheels)",
})

local TopPickersSplit = PickersGroup:AddSplit(2)

TopPickersSplit.Left:AddDatePicker("CompactDate", {
	Title = "Date",
	Style = "Compact",
	Default = { Year = 2025, Month = 4, Day = 1 },
})

TopPickersSplit.Right:AddTimePicker("CompactTime", {
	Title = "Time",
	Style = "Compact",
	Default = { Hour = 8, Minute = 0, Period = "PM" },
})

local MainPickersSplit = PickersGroup:AddSplit(2)

MainPickersSplit.Left:AddDatePicker("InlineDateToggle", {
	Title = "Schedule",
	Style = "Inline",
	WithToggle = true,
	ToggleDefault = true,
	Default = { Year = 2025, Month = 4, Day = 1 },
})

MainPickersSplit.Right:AddTimePicker("WheelTime", {
	Title = "Time (Wheels)",
	Style = "Wheels",
	Default = { Hour = 8, Minute = 0, Period = "PM" },
})

PickersGroup:AddWheelPicker("MultiColOptionsToggle", {
	Title = "Farm Preset (Multi-Column + Toggle)",
	WithToggle = true,
	ToggleDefault = true,
	Columns = {
		{ "Sea Beast", "Terrorshark", "Leviathan", "Darkbeard" },
		{ "Dragonstorm", "Dark Blade", "Godhuman", "Skills" },
		{ "Safe", "Fast", "AFK" },
	},
	Default = { "Sea Beast", "Dragonstorm", "Safe" },
})

-- Tab 5: Appearance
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
	Content = "Ready. Use Appearance or sidebar Search to customize settings.",
	Duration = 6,
})
