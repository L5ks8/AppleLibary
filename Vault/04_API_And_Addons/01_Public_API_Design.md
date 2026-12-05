---
title: Public Luau API Design
tags: [api, luau, ergonomics, developer-experience]
---

# 01 — Public Luau API Design

Zurück zu [[00_Home]] | Vorherig: [[04_Overlays_And_Feedback]] | Weiter zu [[02_Managers_And_Addons]]

Die API bleibt für Umsteiger von `Fluent` und `Obsidian` sofort vertraut, behebt aber typische Schwächen (sauberes Chaining, `:SetValue(val, silent)`, `:Lock()`, klare Defaults).

---

## Beispiel-Aufruf (Ziel-Ergonomie)

```lua
local AppleGlass = loadstring(readfile("Dist/AppleGlassUI.lua"))()

local Window = AppleGlass:CreateWindow({
    Title = "L5ks8 Hub",
    SubTitle = "Second Sea",
    Theme = "AppleGlassDark",
    GlassQuality = "High", -- "High" | "Medium" | "Low" | "Off"
    Size = UDim2.fromOffset(600, 460),
    MinimizeKey = Enum.KeyCode.RightControl,
    TrafficLights = true,
    MobilePill = true,
})

local MainTab = Window:AddTab({ Title = "Farming", Icon = "sword" })
local Section = MainTab:AddSection({ Title = "Sea Beast Hunt", Collapsible = true })

local EnabledToggle = Section:AddToggle("sb.enabled", {
    Title = "Auto Sea Beast",
    Description = "Fährt mit BoatGhost ins Deep Sea und nutzt Dragonstorm.",
    Default = false,
    Callback = function(value)
        print("Sea Beast:", value)
    end,
})

local SpeedSlider = Section:AddSlider("sb.speed", {
    Title = "Boat Speed",
    Min = 50,
    Max = 500,
    Default = 180,
    Rounding = 0,
    Suffix = " s/s",
})

SpeedSlider:OnChanged(function(val)
    print("Speed changed:", val)
end)

local RoleDropdown = Section:AddDropdown("dbv3.role", {
    Title = "Role",
    Values = { "Owner", "Helper" },
    Default = "Owner",
    Searchable = false,
})

AppleGlass:Notify({
    Title = "Apple Glass UI",
    Content = "Erfolgreich geladen.",
    Type = "Success",
    Duration = 3,
})
```

---

## Standard-Methoden pro Hierarchie-Ebene

| Objekt | Wichtige Methoden |
| :--- | :--- |
| **`Library`** | `:CreateWindow(cfg)`, `:Notify(cfg)`, `:SetTheme(name)`, `:SetGlassQuality(q)`, `:SetAccent(color)`, `:Unload()`, `.Options[flag]` |
| **`Window`** | `:AddTab(cfg)`, `:AddTabCategory(name)`, `:SelectTab(idxOrTitle)`, `:Dialog(cfg)`, `:Minimize()`, `:Restore()`, `:Destroy()`, `:SetTitle(t)` |
| **`Tab`** | `:AddSection(cfg)`, `:AddSplit(cfg)`, `:SetVisible(bool)` |
| **`Section`** | `:AddButton`, `:AddToggle`, `:AddSlider`, `:AddDropdown`, `:AddMultiDropdown`, `:AddInput`, `:AddKeybind`, `:AddColorpicker`, `:AddParagraph`, `:AddLabel`, `:AddDivider`, `:AddCodeBlock`, `:AddProgressBar`, `:AddSegmentedControl`, `:SetCollapsed(bool)` |
| **`Element`** | `:SetValue(val, silent)`, `:GetValue()`, `:OnChanged(fn)`, `:SetTitle(s)`, `:SetDesc(s)`, `:SetTooltip(s)`, `:SetVisible(b)`, `:Lock(reason)`, `:Unlock()`, `:Destroy()` |
