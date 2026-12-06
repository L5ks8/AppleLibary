---
title: Apple Glassy UI Library — Master Vault (MOC)
tags: [moc, ui-library, apple-glass, roblox, luau]
status: Active Blueprint
created: 2026-12-05
---

# Apple Glassy UI Library — Knowledge Vault

> **Projekt-Vision:** Eine eigenständige, modulare **Apple macOS Sequoia / visionOS Liquid Glass** UI-Library für Roblox Luau — kompromisslos klar im Design, physikalisch weich über ein eigenes Spring-Motion-System, performant mit 3D/2D-Glassmorphismus (inkl. Fallback für schwächere Geräte) und per Bundler als einzelne `loadstring`-fähige Datei auslieferbar.

---

## Status-Dashboard

| Bereich | Status | Dokument |
| :--- | :--- | :--- |
| GitHub Benchmark | Abgeschlossen | [[01_GitHub_Benchmark]] |
| Ordner-Architektur | Abgeschlossen | [[02_Folder_Architecture]] |
| Lifecycle, State & Hot-Reload | Spezifiziert | [[03_Lifecycle_And_State]] |
| Bundler & Build-Pipeline | Spezifiziert | [[04_Build_And_Bundler]] |
| Apple Liquid Glass Philosophie | Implementiert | [[01_Design_Philosophy]] |
| Glass & Acrylic Engine | Implementiert | [[02_Glass_And_Acrylic_Engine]] |
| Farb-Tokens & Themes | Implementiert | [[03_Color_And_Themes]] |
| Typografie, Grid & Radius | Implementiert | [[04_Typography_And_Spacing]] |
| Motion & Spring-Solver | Implementiert | [[05_Motion_And_Springs]] |
| Reference Style & Tipps | Implementiert | [[06_Reference_Style_And_Tips]] |
| Window, Sidebar & Chrome | Implementiert | [[01_Window_And_Chrome]] |
| Navigation & Layout | Implementiert | [[02_Navigation_And_Layout]] |
| Interaktive Elemente & Dropdowns | Implementiert | [[03_Interactive_Elements]] |
| Overlays & Notifications | Implementiert | [[04_Overlays_And_Feedback]] |
| Public Luau API | Spezifiziert | [[01_Public_API_Design]] |
| Save/Theme/Interface Addons | Spezifiziert | [[02_Managers_And_Addons]] |
| Performance & Executor-Safety | Spezifiziert | [[03_Performance_And_Safety]] |
| Build-Phasen (0 → 7) | Bereit für Umsetzung | [[01_Build_Phases]] |
| Changelog & Ideen-Log | Aktiv gepflegt | [[02_Changelog_And_Notes]] |
| Apple Hub (Blox Fruits Script) | Aktiv im Aufbau | [[00_Hub_Home]] |

---

## System-Architektur (Überblick)

```mermaid
flowchart TD
    Entry["Public Entry (Core/Init)"] --> Registry["Lifecycle & Options Registry"]
    Entry --> Theme["Themes & Design Tokens"]
    Entry --> Glass["Glass & Acrylic Engine"]
    Entry --> Motion["Spring & Tween Motion"]
    Entry --> Icons["Icons & Typography"]

    Glass --> Window["Components: Window / Sidebar / Tab"]
    Theme --> Window
    Motion --> Window
    Icons --> Window

    Window --> Sections["Components: Section / Split / Accordion"]
    Sections --> Elements["Elements: Button / Toggle / Slider / Dropdown / ..."]
    Window --> Overlays["Overlays: Notifications / Modal / Tooltip"]

    Registry --> Addons["Addons: SaveManager / ThemeManager / InterfaceManager"]
    Theme --> Addons
```

---

## Vault-Navigation (Map of Content)

### 01 — Architektur & Engineering
- [[01_GitHub_Benchmark]] — Analyse realer Roblox-UI-Repositories (`Fluent`, `WindUI`, `Obsidian`, `Rayfield`, `MacLib`)
- [[02_Folder_Architecture]] — Verantwortung jedes Ordners, strikte Abhängigkeitsregeln & Register-Limit-Schutz
- [[03_Lifecycle_And_State]] — Generations-Tracking, `Trove`/`Janitor`-Cleanup, Hot-Reload & Signal-Bus
- [[04_Build_And_Bundler]] — Entwicklung in `src/` und Bündelung zu `Dist/main.lua` inkl. `luau-lsp` Check

### 02 — Apple Glassy Design System
- [[01_Design_Philosophy]] — macOS / visionOS Liquid Glass Prinzipien übertragen auf Roblox `GuiObject`
- [[02_Glass_And_Acrylic_Engine]] — Camera-Blur (`7kayoh/Acrylic`-Prinzip), Grain-Textur, Specular `UIStroke` & Quality-Fallback
- [[03_Color_And_Themes]] — Design-Tokens & exakte RGB/Transparenz-Tabellen für 5 Glass-Themes
- [[04_Typography_And_Spacing]] — 4px/8px Grid, konzentrische Eckenradien (`R_inner = max(4, R_outer - Padding)`) & Fonts
- [[05_Motion_And_Springs]] — Eigener Spring-Solver (`stiffness`, `damping`, `mass`), Active-Tab Pill & Hover Sheen
- [[06_Reference_Style_And_Tips]] — Two-Column Referenz-Analyse, `36px+` Control-Center Slider & Dropdown Overlay-Tipps
- [[07_iOS26_Liquid_Glass_Overhaul]] — Apple iOS 26 / macOS 26 Tokens, Pure-Geometry Icons & `AbsoluteContentSize`/Inset Anti-Overlap Fixes
- [[08_MacBook_Monochrome_Design]] — 4 reine Monochrom MacBook-Themes (`MacBookDark`, `MacBookBlack`, `MacBookGrey`, `MacBookWhite`) ohne blaue/bunte UI-Akzente
- [[09_macOS_System_Settings_1to1]] — Exakte 1:1 macOS Sonoma/Sequoia System-Settings-Nachbildung (`GroupedFormStyle`, flache Rows + Inset-Hairlines, `NSPopUpButton`)
- [[10_UIShadow_Minimize_Notifications_And_Accents]] — Native `UIShadow` Gauß-Schatten, Scale-to-Pill Minimize, macOS Notification Banners & Accent Colors (`Graphite`/`Blue`/`Green`/...)
- [[11_Global_Settings_Search_And_Highlight]] — Globale Settings-Suche mit RichText-Highlighting, Score %, Auto-Tab-Navigation, Smooth Scroll & Row-Highlight-Pulse
- [[12_Keybind_Input_Segmented_ColorPicker_And_Inline_Accessories]] — `Keybind`, `Input`, `Segmented`, `ColorPicker` + Inline-Kombinationen (`AddKeybind`/`AddInput`/`AddColorPicker`) in einer Row
- [[13_Dialogs_Steppers_LinearSliders_Pickers_And_SplitLayouts]] — `Dialog`, `Stepper`, blaue `Linear`/`Capsule` Slider, `Date`/`Time`/`Wheel` Pickers (inkl. `WheelScrollSink` & Popover-Isolation) & `AddSplit`
- [[14_Action_Notifications_LiveActivities_Snippets_And_Pointers]] — Apple HIG Notifications (max. 2 Buttons), `LiveActivity`, `Snippet`, `RequireSetting`/`NavigateTo`, Light-Mode Primary Button Fix & macOS `@2x` Pointers

### 03 — Komponenten & Spezifikationen
- [[01_Window_And_Chrome]] — Traffic Lights, Translucency Sidebar, Toolbar, Drag/Resize & Mobile Pill
- [[02_Navigation_And_Layout]] — Tabs, Segmented Controls, Glass Cards, Accordions, Split Layouts & Search
- [[03_Interactive_Elements]] — Komplette Spec aller 14 interaktiven Elemente inkl. States & Edge Cases
- [[04_Overlays_And_Feedback]] — Toast-Stack, Modal Sheets, Tooltips, Context Menus & Mini-HUD Watermark

### 04 — API, Addons & Sicherheit
- [[01_Public_API_Design]] — Fluent-inspiriertes, ergonomisches Luau-API mit sauberem Chaining & `Options[flag]`
- [[02_Managers_And_Addons]] — `SaveManager`, `ThemeManager`, `InterfaceManager` & Icon-System
- [[03_Performance_And_Safety]] — Frame-Budget (`< 0.5 ms` Idle), Memory-Safety, `gethui()`-Parenting & Anti-Konflikt-Isolation

### 05 — Roadmap & Wissenslog
- [[01_Build_Phases]] — Schritt-für-Schritt Umsetzungsplan von Phase 0 bis Phase 7 inkl. Abnahmekriterien
- [[02_Changelog_And_Notes]] — Lebendes Arbeitsprotokoll & Vorlage für neue Features ("der rest kommt nach und nach")

### 06 — Apple Hub (Blox Fruits Script)
- [[00_Hub_Home]] — Master-MOC für den eigenen `AppleHub/`-Ordner
- [[01_GitHub_Hub_Benchmark]] — Analyse realer Blox-Fruits-Hub-Repositories auf GitHub
- [[02_Hub_Folder_Architecture]] — Modulare `AppleHub/src/`-Struktur, Lifecycle & Bundler
- [[03_BloxFruits_AutoFarm_Mechanics]] — Dynamische Quests (Sea 1–3), Fast Attack (`Net`), Bring Mob & UI-Fallstricke
- [[04_Hub_Changelog_And_Notes]] — Lebendes Lern- & Entwicklungsprotokoll des Hubs
- [[05_Prehistoric_MultiAcc_And_Scripting_Guide]] — Prehistoric Island, Multi-Acc, Lava/Golem, Soul Guitar M1, Fruits & Scripting-Guide
