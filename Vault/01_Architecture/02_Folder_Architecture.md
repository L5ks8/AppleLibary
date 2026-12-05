---
title: Folder Architecture & Module Ownership
tags: [architecture, folders, dependencies, luau-limits]
---

# 02 — Ordner-Architektur & Abhängigkeitsregeln

Zurück zu [[00_Home]] | Vorherig: [[01_GitHub_Benchmark]] | Weiter zu [[03_Lifecycle_And_State]]

---

## Vollständiges Verzeichnis-Layout (`Ui Libary/`)

```text
Ui Libary/
├── src/
│   ├── Core/           # Init, Library-Registry, Lifecycle, Signals, Options/Flags
│   ├── Glass/          # 3D Camera Acrylic, Noise-Grain, Specular Stroke, Quality-Fallback
│   ├── Motion/         # Spring-Solver, Tween-Presets, Hover-Sheen, Scale-Feedback
│   ├── Components/     # Window, Sidebar, Tab, Section, Split, ScrollView, Notification, Modal
│   ├── Elements/       # 14 interaktive UI-Elemente (Button, Toggle, Slider, Dropdown, ...)
│   ├── Themes/         # Design-Token Schemata (AppleGlassDark, Light, VisionOS, Graphite, Rose)
│   ├── Icons/          # SF-Symbols-ähnliches / Lucide Icon-Mapping & Sprite-Lookup
│   ├── Addons/         # SaveManager, ThemeManager, InterfaceManager
│   └── Utils/          # SafeInstance-Builder, ColorMath, StringFuzzySearch, ConnectionTrove
├── Assets/
│   ├── Textures/       # Noise-Grain PNGs, Soft-Shadow 9-Slice Maps, Specular Gradients
│   ├── Icons/          # Icon-Atlas Definitionen
│   └── Fonts/          # Font-Mapping Konstanten & Fallbacks
├── Build/
│   ├── Bundler/        # Lua/Python Bundler-Logik für Single-File Output
│   └── Scripts/        # Analyse-Tools (luau-lsp, Register-Limit Checker, Size Audit)
├── Dist/               # Fertig gebündelte Output-Dateien (z.B. AppleGlassUI.lua)
├── Examples/           # Showcase- & Test-Scripts (Minimal, Hub-Example, BloxFruits-Demo)
├── Tests/              # Unit-Tests für Spring-Solver, ColorMath, Config-Serialization
└── Vault/              # Vollständiges Obsidian-Wissensarchiv
```

---

## Modul-Verantwortung im Detail

| Ordner | Zuständigkeit | Was NICHT hinein darf |
| :--- | :--- | :--- |
| `src/Core/` | Einstiegspunkt, Globale Flags/Options, `Signal`-Klasse, `Trove`/`Janitor`, `InstanceGen` | Konkrete Farben oder UI-Instanz-Bäume |
| `src/Glass/` | Camera-Blur-Teile, Frosted-Layer-Builder, `UIStroke`-Gradienten, GPU-Quality-Switch | Business-Logik von Tabs oder Toggles |
| `src/Motion/` | Numerischer Spring-Solver, `RenderStepped` Animations-Scheduler, Presets | Direkte Kenntnis über `SaveManager` oder Config-Dateien |
| `src/Components/` | Strukturelle Container (`Window`, `Sidebar`, `Tab`, `Section`, `Modal`, `Toast`) | Einzelelement-Parsing wie HSV-Colorpicker-Mathematik |
| `src/Elements/` | Reine UI-Controls (`Button`, `Toggle`, `Slider`, `Dropdown`, `Input`, `Keybind`, `Colorpicker`, ...) | Eigene Theme-Definitionen (immer aus `Themes` lesen!) |
| `src/Themes/` | Reine Token-Tabellen + Live-Subscriber für Theme-Updates | Animations-Loops |
| `src/Icons/` | Asset-IDs, `ImageRectOffset`/`ImageRectSize` Tabellen, Fallback auf Emoji/Text-Glyphen | UI-Layout-Logik |
| `src/Addons/` | `SaveManager`, `ThemeManager`, `InterfaceManager` über öffentliche Library-API | Direkter Eingriff in private `Core`-Interna |
| `src/Utils/` | Zustandslose Hilfsfunktionen (`Color.lua`, `Math.lua`, `Text.lua`, `Env.lua`) | Abhängigkeiten auf `Components` oder `Elements` |

---

## Strikte Abhängigkeits-Hierarchie (DAG — keine Zyklen!)

```mermaid
flowchart BT
    Utils["Utils"] --> Core["Core"]
    Utils --> Themes["Themes"]
    Utils --> Icons["Icons"]
    Utils --> Motion["Motion"]
    Themes --> Glass["Glass"]
    Utils --> Glass
    Core --> Components["Components"]
    Themes --> Components
    Glass --> Components
    Motion --> Components
    Icons --> Components
    Components --> Elements["Elements"]
    Core --> Addons["Addons"]
    Themes --> Addons
```

> [!IMPORTANT] Regel gegen zirkuläre `require()`s
> Eine Schicht darf **nur nach unten** (auf frühere Schichten) zugreifen. Wenn `Elements` über ein Event nach oben kommunizieren muss (z. B. Overlay-Dropdown öffnen), nutzt es den Event-Bus / Window-Overlay-Controller aus `Core`/`Components`, nie einen direkten Import nach oben.

---

## Schutz gegen das Luau 200 Top-Level-Local Limit

Roblox/Luau bricht ab, sobald in einem einzelnen Chunk auf Root-Ebene mehr als **200 `local`-Register** belegt werden (`Out of local registers: exceeded limit 200`).
Deshalb gilt für alle Dateien & für den [[04_Build_And_Bundler]]:
1. Jeder Ordner wird beim Bündeln als **einzelne Modul-Closure** `(function() ... return module end)` in `__MODULES["path"]` gekapselt — damit hat jedes Modul seinen eigenen 200-Register-Scope!
2. Top-Level im finalen Bundle existieren maximal **5–10 Locals** (`__MODULES`, `__CACHE`, `__require`, `Library`).
3. In `Build/Scripts/` läuft nach jedem Bundle ein automatischer AST-/Regex-Check, der `TopLevelLocals < 50` erzwingt.
