# AppleLibary — Apple Glassy Roblox Luau UI Library

A modular **macOS & visionOS Liquid Glass** UI library for Roblox Luau, designed around translucent slate/obsidian panels, subtle `1px` specular edges, smooth spring motion, and an Obsidian architecture Vault.

---

## Features

- **MainFrame & Chrome (`Window`, `Tab`, `Section`):**
  - Authentic 1:1 macOS Sonoma / Sequoia System Settings split-view (`740×500`, `12px` outer radius): flush `215px` translucent sidebar (`28px` rows, global **Search Results** with RichText match highlights, click-to-navigate + smooth scroll + target row highlight pulse, `×` clear button, Avatar profile), `52px` unified titlebar with working `< >` history buttons, and `1px` dividers
  - Signature macOS `GroupedFormStyle` sections (header outside above `10px` card, flat rows with `12px`-inset `1px` hairlines — zero nested boxes)
  - Smooth **Apple Scale-to-Pill** Minimize & Restore animations (`RightControl` or yellow traffic dot), native **`UIShadow`** Gaussian window/popover elevation, and optional background vibrancy blur / dim vignette
  - Dedicated top-level `OverlayLayer` (`ZIndex = 500+`) with inset-immune `NSMenu` placement
- **Interactive Controls (Monochrome Chrome + macOS Blue Toggles):**
  - **Toggles:** Native `38×22px` macOS switch (`18×18px` knob, macOS Blue when enabled)
  - **Checkboxes:** Crisp `16×16px` (`Radius = 4`) rounded macOS monochrome checkbox
  - **Sliders:** Wide `26px` MacBook Control Center capsule bars with integrated circular knob & clean right value readout
  - **Dropdowns (`NSPopUpButton` + `NSMenu`, all variants):**
    - `Small Dropdown` (with & without searchbar)
    - `Big Dropdown` (with optional description, with & without searchbar)
    - `Multi-Select Dropdown` (with & without searchbar, leading checkbox column)
  - **Buttons:** Native `24px` (`Radius = 6`) macOS push buttons (`Primary`, `Secondary`, `Destructive` outlined)
  - **Keybind, Input, Segmented & ColorPicker (`AddKeybind`, `AddInput`, `AddSegmented`, `AddColorPicker`):** Standalone rows with Global Search support, HSV/Hue/Opacity popover color picker, `Toggle`/`Hold`/`Always` keybind modes, numeric/clearable text fields, and sliding segmented pill switches
  - **Inline Row Accessories:** Combine `Keybind`, `Input`, or `ColorPicker` directly inside `Toggle`, `Button`, or `Checkbox` rows via config or chaining (`toggle:AddKeybind(...)`, `button:AddInput(...)`)
  - **Paragraphs & Notifications:** Flat info rows & 1:1 macOS Sonoma/Sequoia top-right notification banners (`36×36` squircle bell badge, hover close button, pause on hover)
- **4 Live Monochrome MacBook Themes & Glass Quality Levels:**
  - Themes: `MacBookDark`, `MacBookBlack`, `MacBookGrey`, `MacBookWhite` (pure black, dark charcoal, light grey & crisp white frosted glass; only toggles are macOS Blue)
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
│   ├── Elements/            # Button, Toggle, Checkbox, Slider, Dropdown, Paragraph, AccentPicker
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
