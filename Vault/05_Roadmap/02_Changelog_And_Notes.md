---
title: Changelog, Decisions & Expanding Ideas Log
tags: [roadmap, changelog, notes, vault-log]
---

# 02 — Changelog & Ideen-Log (*„Der Rest kommt nach und nach“*)

Zurück zu [[00_Home]] | Vorherig: [[01_Build_Phases]]

Dieser Bereich dient als lebendiges Logbuch für alle künftigen Design-Ideen, Referenzen, Asset-IDs, Tweaks und Entscheidungen rund um unsere **Apple Glassy UI Library**.

---

## Eintrag #1 — 2026-12-05: Projektstart, GitHub-Benchmark & Vault-Aufbau

- **GitHub-Recherche durchgeführt:**
  - `dawid-scripts/Fluent`: Trennung in `src/Acrylic`, `src/Components`, `src/Elements`, `src/Themes`, `Addons/`, `Assets/`, `build/`.
  - `Footagesus/WindUI`: `src/components`, `src/elements`, `src/themes`, `src/Icons/` Submodul + `default.project.json`.
  - `deividcomsono/Obsidian`, `SiriusSoftwareLtd/Rayfield`, `biggaboy212/Maclib`: Root-/Single-File-Distribution für `loadstring` + `SaveManager`/`ThemeManager`.
- **Ordner-Layout unter `Ui Libary/` erstellt:**
  - `src/` (`Core`, `Glass`, `Motion`, `Components`, `Elements`, `Themes`, `Icons`, `Addons`, `Utils`)
  - `Assets/` (`Textures`, `Icons`, `Fonts`)
  - `Build/` (`Bundler`, `Scripts`)
  - `Dist/`, `Examples/`, `Tests/`, `Vault/` (`01_Architecture` → `05_Roadmap`)
- **Apple Glassy UI Vault angelegt (19 Dokumente):**
  - Komplette Spezifikation für Glass-Engine, Specular `UIStroke`, 5 Themes, konzentrische Radien, Spring-Solver, macOS Window-Chrome, alle 14 Elemente, Overlays, Addons und Phase 0–7 Roadmap.

### Eintrag #2 — Erste vollständige Apple Glassy UI Library Implementierung & Showcase
- **Implementierte Module (`src/`):**
  - Core & Foundation: `Utils/Color.lua`, `Utils/Instance.lua`, `Core/Signal.lua`, `Core/Trove.lua`, `Core/Runtime.lua`, `Motion/Spring.lua`, `Core/Init.lua`
  - Glass & Layout: `Themes/Themes.lua` (4 Themes: `AppleGlassDark`, `ObsidianGlass`, `AppleGlassLight`, `VisionOSFrost`), `Glass/GlassSurface.lua`, `Components/Notification.lua`, `Components/Section.lua`, `Components/Tab.lua`, `Components/Window.lua`
  - Elemente: `Button.lua`, `Toggle.lua`, `Checkbox.lua`, `Slider.lua` (`36px–40px` Control-Center Capsule Bars), `Dropdown.lua` (`Small`, `Big`, jeweils mit/ohne `Searchbar`, sowie `Multi-Select`), `Paragraph.lua`
- **Build & Showcase:**
  - `Build/Bundler/bundle.py` erzeugt `Dist/AppleGlassUI.lua` und `Dist/Showcase_Runnable.lua` (über `Examples/Showcase.lua`).
  - Vault erweitert um [[06_Reference_Style_And_Tips]].

### Eintrag #3 — Apple iOS 26 Liquid Glass Overhaul & Zero-Overlap Architektur (v2.0.0)
- **Overlap- & Bugfixes:**
  - `AutomaticSize = None` + deterministische `AbsoluteContentSize` Sync in `Section.lua`, `Tab.lua` & `TextService:GetTextSize` in `Paragraph.lua`.
  - `OverlayLayer.AbsolutePosition`-relative Popover-Berechnung (100% immun gegen `IgnoreGuiInset`-Versatz) + Single-Popover Registry in `Window.lua`.
  - Pure-Geometry Vektor-Icons in `src/Utils/Icons.lua` statt Unicode-Glyphs (`□`-Fix), fester `textCut` gegen Label-/Pill-Kollisionen.
  - Floating Inset macOS 26 Sidebar mit Live-Tab-Suchleiste, iOS 26 Elongated Toggle (`52x28px`), Value-Badge auf `38-42px` Slidern, mehrschichtige Drop Shadows & `WorldBlur = false` Default.
- **Verifikation:** Bounding-Box Audit über alle 4 Tabs (`Overlaps = 0`), Live-Screenshots via `roblox-mcp` (`Controls`, `Sliders`, geöffnetes `BigWithSearch`-Popover) & Vault-Update [[07_iOS26_Liquid_Glass_Overhaul]].

### Eintrag #4 — Pure Monochrome MacBook Design (`MacBookDark`, `MacBookBlack`, `MacBookGrey`, `MacBookWhite`)
- **Design-Umstellung:**
  - Alle 4 Themes auf reine Graustufen/Schwarz/Weiß-Tokens ohne blaue, grüne, lila oder rote UI-Elemente umgestellt (`src/Themes/Themes.lua`).
  - `Tab.lua` auf macOS-Finder-Pill umgestellt, `Section.lua` ohne farbige Dots, `Slider.lua` / `Toggle.lua` / `Checkbox.lua` / `Button.lua` / `Dropdown.lua` / `Notification.lua` rein monochrom mit erhöhter Glas-Transparenz.
- **Hotfix bei Live-Theme-Switch:** `{ __mode = "k" }` in `Themes.lua` durch starke `bindings`-Table + `Themes.ClearBindings()` ersetzt, nachdem ein `MacBookWhite`-Screenshot zeigte, dass Luau GC einzelne Wrapper-Keys entfernt hatte. Erneut in `MacBookDark` & `MacBookWhite` per Screenshot verifiziert.
- **Vault:** Neu angelegt [[08_MacBook_Monochrome_Design]].

### Eintrag #5 — 1:1 macOS System Settings Nachbildung (Zero-Clutter GroupedFormStyle)
- **Kompletter 1:1 Umbau nach Apple HIG / macOS Sonoma & Sequoia Specs:**
  - `Window.lua` (`740×500`, `Radius = 12`): Bündige `215px` Sidebar ohne Footer-Clutter + echte `< >` History-Buttons in der `52px` Titlebar (`15px Bold` Titel).
  - `Section.lua`: Echtes macOS `GroupedFormStyle` — Titel außerhalb über der `10px`-Card, flache Zeilen ohne Doppel-Rahmen und `12px`-eingerückte `1px`-Trennlinien.
  - `Button.lua` (`24px` Push Button), `Toggle.lua` (`38×22px` Switch), `Checkbox.lua` (`16×16px`), `Slider.lua` (`26px` Control Center Capsule mit Rund-Knob), `Dropdown.lua` (`NSPopUpButton` Double-Chevron-Badge + `NSMenu`-Popover mit linker Checkmark-Spalte), `Utils/Icons.lua` (`DoubleChevron`, `ChevronLeft`).
- **Live-Verifikation (`L5ks8`):** `Overlaps = 0`, 4 echte OS-Screenshots geprüft (*General*, *Control Center*, geöffnetes *NSMenu*-Popover, *MacBookWhite* Light Mode) & [[09_macOS_System_Settings_1to1]].

---

## Vorlage für nächste Einträge (kopieren & ergänzen)

```markdown
## Eintrag #X — YYYY-MM-DD: <Kurztitel>
- **Idee / Entscheidung:** ...
- **Betroffene Module:** [[...]]
- **Asset-IDs / Werte / Screenshots:** ...
- **Nächster Schritt:** ...
```

---

## Parkplatz für kommende Ideen (Backlog)
- [ ] Genaue Asset-IDs für Tileable Noise Grain Texture & Soft-Shadow 9-Slice PNG testen & in `Assets/Textures/` ablegen.
- [ ] Icon-Atlas (SF-Symbols-Stil oder Lucide SVG→PNG Sheet) für `src/Icons/` festlegen.
- [ ] Decide: Soll die Traffic-Light-Reihe auch einen optionalen `"Compact Sidebar"` Collapse-Button bekommen?
- [ ] Decide: Optionaler `"Custom Background Image"` / Subtiler Wallpaper-Overlay im Window-Backdrop?
