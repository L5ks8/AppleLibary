# AppleLibary — Apple Glassy Roblox Luau UI Library

A modular **macOS & visionOS Liquid Glass** UI library for Roblox Luau, designed around translucent slate/obsidian panels, subtle `1px` specular edges, smooth spring motion, and an Obsidian architecture Vault.

---

## Features

- **MainFrame & Chrome (`Window`, `Tab`, `Section`):**
  - Two-column macOS translucent split-view window (`840×530`) with darker left sidebar & crisp `1px` vertical hairline divider
  - Traffic-light dots (`Close`, `Minimize`, `Theme Info`), circular player `AvatarHeadShot` + `@username`, sliding active tab indicator, white pill footer CTA & compact minimize button
  - Floating glass restore pill & configurable toggle keybind (`RightControl` by default)
  - Dedicated top-level `OverlayLayer` (`ZIndex = 500+`) and automatic `Lighting` `BlurEffect` cleanup
- **Interactive Controls:**
  - **Toggles:** iOS-style pill switch with spring thumb animation
  - **Checkboxes:** Rounded Apple glass checkbox with crisp `✓` indicator
  - **Sliders:** Chunky `36px–40px` tall Apple Control Center liquid-glass capsule bars (full-height fill, inline Title + Value readout, locks window drag while sliding)
  - **Dropdowns (all variants):**
    - `Small Dropdown` (with and without searchbar)
    - `Big Dropdown` (with optional description, with and without searchbar)
    - `Multi-Select Dropdown` (with and without searchbar, live selection summary)
  - **Buttons:** `Primary` (high-contrast white pill), `Accent`, `Secondary`, `Destructive`
  - **Paragraphs & Notifications:** Status/info cards and floating glass toast notifications with countdown progress bars
- **4 Live Monochrome MacBook Themes & Glass Quality Levels:**
  - Themes: `MacBookDark`, `MacBookBlack`, `MacBookGrey`, `MacBookWhite` (pure black, dark charcoal, light grey & crisp white frosted glass)
  - Quality: `High`, `Medium`, `Low`, `Off`

---

## Folder Structure

```text
├── Assets/                  # Fonts, icons, textures
├── Build/
│   ├── Bundler/bundle.py    # Portable Python bundler -> Dist/
│   └── Scripts/
├── Dist/
│   ├── AppleGlassUI.lua     # Single-file bundled library (3 top-level locals)
│   └── Showcase_Runnable.lua# Zero-dependency runnable showcase
├── Examples/
│   └── Showcase.lua         # Complete feature & control showcase
├── src/
│   ├── Components/          # Window, Tab, Section, Notification
│   ├── Core/                # Init, Runtime, Signal, Trove
│   ├── Elements/            # Button, Toggle, Checkbox, Slider, Dropdown, Paragraph
│   ├── Glass/               # GlassSurface engine & backdrop blur
│   ├── Motion/              # Spring & Tween presets
│   ├── Themes/              # Color tokens & reactive theme binding
│   └── Utils/               # Color & Instance helpers
├── Tests/
└── Vault/                   # Full Obsidian architecture & Apple Glass design docs
```

---

## Quick Start

### Option A — Run the complete live Showcase directly
Execute [`Dist/Showcase_Runnable.lua`](Dist/Showcase_Runnable.lua) in your Roblox client or via `loadstring`.

### Option B — Load the bundled library in your own script
```lua
local Library = loadstring(readfile("Dist/AppleGlassUI.lua"))()

local Window = Library:CreateWindow({
	Title = "Apple Glass UI",
	Subtitle = "macOS & visionOS Frosted UI",
	Theme = "AppleGlassDark",
	GlassQuality = "High",
})

local MainTab = Window:AddTab({
	Title = "Controls",
	Subtitle = "Toggles, Tall Capsule Sliders & Dropdowns",
})

local Section = MainTab:AddSection({ Title = "Core Controls" })

Section:AddToggle("ExampleToggle", {
	Title = "iOS Pill Switch",
	Default = true,
	Callback = function(v) print("Toggle:", v) end,
})

Section:AddSlider("CapsuleSlider", {
	Title = "Control Center Opacity",
	Min = 0,
	Max = 100,
	Default = 75,
	Suffix = "%",
	Height = 38,
	Callback = function(v) print("Slider:", v) end,
})

Section:AddBigDropdown("FeaturePicker", {
	Title = "Big Searchable Dropdown",
	Searchable = true,
	Values = { "Option A", "Option B", "Option C" },
	Default = "Option A",
})
```

---

## Rebuilding `Dist/`

From the repository root, run:

```bash
python Build/Bundler/bundle.py
```

This bundles `src/` into `Dist/AppleGlassUI.lua` and generates `Dist/Showcase_Runnable.lua`.
