---
title: Build Phases Roadmap (Phase 0 to Phase 7)
tags: [roadmap, phases, planning, milestones]
---

# 01 — Umsetzungs-Roadmap (Phase 0 → Phase 7)

Zurück zu [[00_Home]] | Vorherig: [[03_Performance_And_Safety]] | Weiter zu [[02_Changelog_And_Notes]]

Jede Phase baut sauber auf der vorherigen Schicht auf (Bottom-Up gemäß [[02_Folder_Architecture]]) und hat ein klares Abnahmekriterium.

---

## Phase 0 — Fundament & Utilities *(Aktuell: Ordner & Vault fertig!)*
- **Module:** `src/Utils/Color.lua`, `src/Utils/Math.lua`, `src/Utils/Env.lua`, `src/Core/Signal.lua`, `src/Core/Trove.lua`, `src/Core/Runtime.lua`.
- **Abnahme:** Unit-Tests in `Tests/` für `Signal`, `Trove` (Zero-Leak) & `ColorMath` laufen fehlerfrei.

## Phase 1 — Design-Tokens & Motion-Engine
- **Module:** `src/Themes/Tokens.lua`, `AppleGlassDark.lua`, `AppleGlassLight.lua`, `VisionOSFrost.lua`, `src/Motion/Spring.lua`, `src/Motion/Animator.lua`.
- **Abnahme:** Spring-Solver erreicht Target exakt ohne Oszillations-Leaks; Live-Theme-Wechsel aktualisiert Subscriber.

## Phase 2 — Apple Glass & Acrylic Engine
- **Module:** `src/Glass/GlassSurface.lua`, `src/Glass/CameraAcrylic.lua`, `src/Glass/QualityController.lua`.
- **Abnahme:** 5-Lagen Glass-Surface rendert sauber mit Specular `UIStroke`, Noise-Grain, Soft Shadow und `High`/`Medium`/`Low`/`Off`-Switch inkl. `Lighting`-Wiederherstellung.

## Phase 3 — Window, Chrome, Sidebar & Tabs
- **Module:** `src/Icons/`, `src/Components/Window.lua`, `Sidebar.lua`, `Tab.lua`, `Section.lua`, `ScrollView.lua`, `MobilePill.lua`.
- **Abnahme:** macOS Traffic Lights, Smooth Drag, Corner Resize, Sliding Active-Tab Pill und responsive Viewport-Anpassung funktionieren in Roblox Live (`roblox-mcp`).

## Phase 4 — Core Interaktive Elemente (Set A)
- **Module:** `src/Elements/BaseElement.lua`, `Button.lua`, `Toggle.lua`, `Slider.lua`, `Paragraph.lua`, `Label.lua`, `Divider.lua`.
- **Abnahme:** Alle Controls reagieren auf Klick, Hover, Drag (inkl. Slider-Drag-Lock) und `:SetValue(v, silent)` / `:Lock()`.

## Phase 5 — Komplexe Elemente & Overlays (Set B)
- **Module:** `Dropdown.lua`, `MultiDropdown.lua`, `Input.lua`, `Keybind.lua`, `Colorpicker.lua`, `CodeBlock.lua`, `ProgressBar.lua`, `SegmentedControl.lua`, `Components/Notification.lua`, `Modal.lua`, `Tooltip.lua`, `ContextMenu.lua`.
- **Abnahme:** Popovers clippen niemals im ScrollFrame, Dropdown-Suche & HSV-Colorpicker arbeiten flüssig, Notifications stapeln sauber per Spring.

## Phase 6 — Addons & Bundler
- **Module:** `src/Addons/SaveManager.lua`, `ThemeManager.lua`, `InterfaceManager.lua`, `Build/Bundler/`, `Build/Scripts/`.
- **Abnahme:** `Dist/AppleGlassUI.lua` baut reproduzierbar, besteht `luau-lsp analyze` (`SyntaxErrors = 0`), `< 20` Top-Level `local`s, und `Examples/Showcase.lua` läuft sauber in Blox Fruits per `roblox-mcp`.

## Phase 7 — Migration & Polishing
- Optional: Erstes echtes Hub-Script (z. B. `auto_darkblade_v3.lua` oder ein neuer Showcase) auf `AppleGlassUI` migrieren, Mobile-Layout & Performance-Audit feinschleifen.
