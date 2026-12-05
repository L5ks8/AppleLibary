---
title: GitHub UI Library Benchmark
tags: [architecture, benchmark, github, fluent, windui, obsidian, rayfield, maclib]
---

# 01 — GitHub Benchmark bekannter Roblox UI Libraries

Zurück zu [[00_Home]] | Weiter zu [[02_Folder_Architecture]]

Um den idealen Ordner-Aufbau für unsere eigene **Apple Glassy UI Library** festzulegen, wurden 5 bekannte Open-Source Roblox UI Libraries auf GitHub verglichen.

---

## Vergleich der Repository-Strukturen

| Library | GitHub / Quelle | Struktur-Typ | Kernordner im Repo | Haupt-Stärke | Schwäche / Lücke |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Fluent** | `dawid-scripts/Fluent` | Modular + Bundler | `src/Acrylic`, `src/Components`, `src/Elements`, `src/Themes`, `Addons/`, `Assets/`, `build/` | Saubere Trennung von Glass-Effekt (`Acrylic`) & Elementen; Addon-Konzept (`SaveManager`, `InterfaceManager`) | Bundling nötig; ältere Themes wenig Apple-like |
| **WindUI** | `Footagesus/WindUI` | Rojo + Submodule | `src/components`, `src/elements`, `src/themes`, `src/Icons`, `.github/workflows/`, `main.lua`, `default.project.json` | Sehr modernes UI; starkes Icon-Submodul (`Lucide`, `Craft`, `Geist`, `Solar`); reichhaltige Elemente (`Code`, `ProgressBar`, `Dialog`) | Wenig Fokus auf eigene Motion-/Glass-Layer-Trennung |
| **Obsidian** | `deividcomsono/Obsidian` | Root + Addons | `Library.lua`, `Example.lua`, `addons/SaveManager.lua`, `addons/ThemeManager.lua`, `assets/` | Extrem leichtgewichtige `Options`/`Toggles`-Registry; direkt via `loadstring` nutzbar | Monolithische `Library.lua` wird bei >3.000 Zeilen unübersichtlich |
| **Rayfield** | `SiriusSoftwareLtd/Rayfield` | Flat Single-File (`gen2` mit `src/`) | `source.lua`, `Documentation.md` (bzw. `src/` in `gen2`) | Direktes `loadstring` ohne Build-Step; sehr bekanntes Flag-System | Schwer wartbar als Einzeldatei ohne Bundler |
| **MacLib** | `biggaboy212/Maclib` | Streamlined Single-File / Root | Root-Script-Fokus für Executors | macOS-Ästhetik (Traffic Lights, abgerundete Sidebar, sauberes Spacing) | Keine strikte modulare Vault-/Token-Trennung für Erweiterungen |

---

## Detaillierte Erkenntnisse pro Library

### 1. `dawid-scripts/Fluent`
```text
Fluent/
├── Addons/           (InterfaceManager.lua, SaveManager.lua)
├── Assets/
├── build/
└── src/
    ├── Acrylic/      (3D Glass-Blur & Noise-Texturen nach 7kayoh/Acrylic)
    ├── Components/   (Window.lua, Tab.lua)
    ├── Elements/     (Button, Toggle, Slider, Dropdown, Colorpicker, Keybind, Input, Paragraph)
    └── Themes/       (Dark.lua, Aqua.lua, ...)
```
**Was wir übernehmen:** Strikte Trennung zwischen `Glass/`, `Components/`, `Elements/`, `Themes/` und `Addons/`.

### 2. `Footagesus/WindUI`
```text
WindUI/
├── src/
│   ├── Icons/
│   ├── components/   (Window, Tab, Section, Dialog, Popup, Notification)
│   ├── elements/     (Button, Toggle, Slider, Dropdown, Input, Colorpicker, Keybind, Paragraph, Code, ProgressBar)
│   └── themes/
├── main.lua
├── main_example.lua
└── default.project.json
```
**Was wir übernehmen:** Umfangreiches Element-Set (inkl. `CodeBlock`, `ProgressBar`, `Dialog`, `Popup`) und dediziertes `Icons/`-Modul statt verstreuter Asset-IDs.

### 3. `deividcomsono/Obsidian` & `Rayfield` & `MacLib`
- **Obsidian:** Klare Trennung zwischen Kern-Library und `Addons/` (`SaveManager`, `ThemeManager`) sowie flache, blitzschnelle `Options`-Zugriffe.
- **Rayfield / MacLib:** Zeigen, dass Endnutzer am Ende **eine einzige Datei** (`Dist/main.lua`) per `loadstring` ausführen wollen — aber Entwickler trotzdem saubere Module in `src/` brauchen.

---

## Entscheidung für unsere Hybrid-Architektur

Wir kombinieren:
1. **Entwickeln wie Fluent + WindUI** in sauber getrennten Modulen unter `src/` (`Core`, `Glass`, `Motion`, `Components`, `Elements`, `Themes`, `Icons`, `Addons`, `Utils`).
2. **Designen wie macOS Sequoia / visionOS** mit einem dedizierten `src/Glass/`- und `src/Motion/`-Layer (etwas, das keiner der Benchmarks gleichzeitig sauber kapselt).
3. **Ausliefern wie Rayfield / Obsidian** über `Build/Bundler/` in eine einzelne Datei unter `Dist/`, die mit `loadstring` + Executor-Umgebungen (`Volt`, etc.) und `luau-lsp` kompatibel bleibt.
4. **Dokumentieren im `Vault/`**, damit jedes Feature vor dem Coden exakt durchdacht wird.
