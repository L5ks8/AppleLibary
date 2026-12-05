---
title: Managers, Addons & Icon Registry
tags: [addons, save-manager, theme-manager, icons]
---

# 02 — Addons (`SaveManager`, `ThemeManager`, `InterfaceManager`) & Icons

Zurück zu [[00_Home]] | Vorherig: [[01_Public_API_Design]] | Weiter zu [[03_Performance_And_Safety]]

---

## 1. `SaveManager` (`src/Addons/SaveManager.lua`)

Speichert automatisch alle in `Library.Options` registrierten Elemente als JSON per `writefile` / `readfile` / `isfile` / `makefolder`:

- **Ordnerstruktur im Executor-Workspace:**
  `AppleGlassConfigs/<GameOrHubFolder>/profiles/<ProfileName>.json` + `autoload.txt`
- **Features:**
  - `:SetFolder("L5ks8Hub/BloxFruits")`
  - `:IgnoreFlags({ "dbv3.enabled" })` — gefährliche Start-Toggles bleiben beim Reload aus!
  - `:SetPerAccount(true)` — hängt optional `LocalPlayer.UserId` an, damit `L5ks8` (Owner) und `Jdjdjdjduwbdb` (Helper) getrennte Rollen speichern können!
  - Serialisiert sicher `Color3` → `{ r, g, b }`, `Enum.KeyCode` → `"KeyCode.G"`, Tabellen & Primitives.
  - `:Load(name, silent)` setzt beim Start `silent` oder respektiert `UIInitializing`, damit `SaveConfig` beim initialen Laden niemals Dateien korrumpiert!

---

## 2. `ThemeManager` (`src/Addons/ThemeManager.lua`)

- Erzeugt per `:ApplyToSection(section)` direkt fertige UI-Controls:
  - Theme-Dropdown (`AppleGlassDark`, `AppleGlassLight`, `VisionOSFrost`, `GraphiteMidnight`, `RoseGlass`)
  - `Accent Color` Colorpicker
  - `Glass Quality` Dropdown (`High`, `Medium`, `Low`, `Off`)
  - `Custom Background Transparency` Slider
- Alle UI-Elemente sind über schwache Token-Referenzen (`ThemeSubscriber`) angebunden → Themewechsel wirkt **sofort ohne Fenster-Neubau**.

---

## 3. `InterfaceManager` (`src/Addons/InterfaceManager.lua`)

- Bietet fertige Einstellungen für:
  - `Minimize Keybind`
  - `Reduce Motion` Toggle (deaktiviert Spring-Animationen für maximale Performance)
  - `Show Watermark Pill` Toggle
  - `Window Scale` (`0.85x` – `1.15x` für 4K oder kleine Screens)

---

## 4. `Icons` Registry (`src/Icons/`)

Inspiriert von `Footagesus/WindUI`:
- Einheitliche Icon-Auflösung via `Icons.Resolve(nameOrAssetId)`:
  1. Bereits komplette `rbxassetid://...` URL → direkt nutzen.
  2. Bekannter Name aus `Icons/LucideMap.lua` (z. B. `"sword"`, `"anchor"`, `"settings"`, `"link"`, `"shield"`, `"refresh-cw"`, `"search"`) → passendes Sprite-Sheet `ImageRectOffset` / `ImageRectSize` oder Asset-ID zurückgeben.
  3. Unbekannt → leiser Fallback auf sauberen Platzhalter / kein Icon ohne Layout-Verschiebung.
