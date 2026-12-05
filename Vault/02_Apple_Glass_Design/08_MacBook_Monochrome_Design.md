---
tags:
  - design
  - macos
  - monochrome
  - glass
status: implemented
---

# 08 — MacBook Monochrome Frosted Glass Design System

> Konsequentes Apple / MacBook Design ausschließlich in **Schwarz, Dunkelgrau (Charcoal/Graphite), Hellgrau und Weiß** — ohne blaue, grüne, lila oder rote UI-Akzentflächen.

---

## 1. Die 4 reinen Monochrom-Themes ([Themes.lua](../../src/Themes/Themes.lua))

| Theme | Charakter | WindowBg | SidebarBg | Accent / Inverse |
|---|---|---|---|---|
| `MacBookDark` | Translucent Dark Grey Finder-Glas (Standard) | `rgb(22,22,24)` @ `0.16` | `rgb(16,16,18)` @ `0.20` | `rgb(242,242,245)` / `rgb(18,18,20)` |
| `MacBookBlack` | Tiefschwarzes OLED / Dynamic-Island Glas | `rgb(10,10,11)` @ `0.12` | `rgb(6,6,7)` @ `0.14` | `rgb(255,255,255)` / `rgb(10,10,12)` |
| `MacBookGrey` | Helles Space-Aluminum Grau | `rgb(216,216,220)` @ `0.16` | `rgb(202,202,207)` @ `0.20` | `rgb(28,28,30)` / `rgb(248,248,250)` |
| `MacBookWhite` | Reines Weißes MacBook Frosted Glass | `rgb(248,248,250)` @ `0.12` | `rgb(238,238,242)` @ `0.16` | `rgb(22,22,24)` / `rgb(255,255,255)` |

---

## 2. Drei-Stufen Neutral-Grau Hierarchie & Vibrancy

- Basierend auf der nativen macOS Dark/Light Mode Vibrancy (`R ≈ G ≈ B`):
  - **Deepest (`SidebarBg` / `WindowBg`):** Transparent genug (`0.12–0.20`), damit die Szene dahinter sanft durchscheint.
  - **Mid (`CardBg`):** Saubere Abgrenzung ohne grelle Schatten innerhalb des Fensters.
  - **Elevated (`ControlBg`, `ElevatedPillBg`):** Subtile graue/weiße Buttons, Finder-inspirierte aktive Tab-Pills und kontrastierende `1px` Specular Borders.
- **Control Center Slider & Switches:**
  - `Slider`: Transparentes Silber-/Graphit-Frosted-Fill (`SliderFill` @ `0.72–0.82`) mit klarer `3px` Leading-Edge-Linie und abgesetztem `ValueBadge`.
  - `Toggle`: Monochromer Track (`ToggleOnBg` / `ToggleOffBg`) mit kontrastierendem Thumb (`ToggleThumbOn` / `ToggleThumbOff`).
  - `Checkbox`: `Accent`-Fläche mit `AccentInverse`-Checkmark.

---

## 3. Wichtige Engineering-Erkenntnis (Roblox Luau Weak Tables)

- **Bug-Fix in `Themes.lua`:** `setmetatable({}, { __mode = "k" })` auf `Instance`-Referenzen in `Themes.Bind` führte nach kurzer Zeit dazu, dass Luau's Garbage Collector Wrapper-Referenzen auf ungebundene UI-Teile (z. B. `Sidebar`, `Primary Pill`, `Row`-Labels) entfernte, obwohl sie noch in `ScreenGui` lagen.
- **Lösung:** Starke Table `bindings = {}` + explizites Bereinigen über `Themes.ClearBindings()` bei `CreateWindow()` / `Unload()` sowie Pruning wenn `not inst.Parent`. Dadurch schaltet `MacBookDark -> MacBookBlack -> MacBookGrey -> MacBookWhite` ausnahmslos jedes Element live um.

---

Zurück zur [[00_Home|Vault-Startseite]] · Weiter zu [[02_Changelog_And_Notes|Changelog]]
