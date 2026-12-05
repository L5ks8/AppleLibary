---
tags:
  - design
  - macos
  - system-settings
  - 1to1
status: implemented
---

# 09 — 1:1 macOS Sonoma / Sequoia System Settings Architecture

> Exakte 1:1 Nachbildung der nativen macOS Systemeinstellungen ohne unnötiges UI-Clutter oder verschachtelte Doppel-Rahmen.

---

## 1. Verbindliche Pixel-Spezifikation (Apple HIG / AppKit)

| Komponente | Maß / Regel | Implementiert in |
|---|---|---|
| **Fenster (`MainFrame`)** | `740×500px`, Außenradius `12px`, `1px` Hairline + Shadow | [[Window]] (`src/Components/Window.lua`) |
| **Linke Sidebar** | Bündig links `215px` breit (ohne Innenabstand/Footer-Ballast) | `src/Components/Window.lua` |
| **Traffic Lights** | `12×12px` Kreise bei `X = 18, 38, 58`, `Y = 18` | `src/Components/Window.lua` |
| **Sidebar Search & Account** | Suchfeld `28px` (`Radius = 6`), Account-Row `44px` (`32px` Avatar) | `src/Components/Window.lua` |
| **Sidebar Tab Rows** | `28px` Höhe, `Radius = 6`, einzeilig mit Graphite-Pill | `src/Components/Tab.lua` |
| **Titlebar rechts** | `52px` Höhe, `< >` History-Buttons + `15px Bold` Titel + `1px` Linie | `src/Components/Window.lua` |
| **`GroupedFormStyle` Section** | Header **außerhalb über** der Box (`13px Bold`), Card `Radius = 10` | `src/Components/Section.lua` |
| **Flat Rows + Inset Divider** | `40px`/`52px` transparente Rows, `12px` eingerückte `1px` Trennlinien | `src/Components/Section.lua` |
| **Push Button** | `24px` hoch, `Radius = 6`, Auto-Breite via `TextService` | `src/Elements/Button.lua` |
| **Switch (`NSSwitch`) & Checkbox** | Switch `38×22px` (`18×18px` Knob), Checkbox `16×16px` (`Radius = 4`) | `Toggle.lua`, `Checkbox.lua` |
| **Control Center Slider** | `26px` Kapsel-Balken mit vollflächigem Monochrom-Fill & Rund-Knob | `src/Elements/Slider.lua` |
| **`NSPopUpButton` & `NSMenu`** | `18×18` Double-Chevron-Badge, `8px`-Radius Menü, Checkmark **links** | `src/Elements/Dropdown.lua` |

---

## 2. Anti-Clutter-Regeln

1. **Keine verschachtelten Boxen:** Reihen innerhalb einer Section haben keinen eigenen Rahmen oder Corner-Radius — nur flache Zeilen getrennt durch `12px`-eingerückte `1px`-Haarlinien.
2. **Kein unnötiger Sidebar-Ballast:** Keine unteren Giant-Pill-Buttons, keine Marken-Badges, keine bunten vertikalen Balken oder Dots.
3. **Echte Navigation:** Die `<` und `>` Chevrons in der Titlebar navigieren tatsächlich durch den Tab-Verlauf (`_history`).

## 3. Fenster-Polish (seit [[02_Changelog_And_Notes|Eintrag #6]])

| Thema | Verbindliche Regel | Modul |
| :--- | :--- | :--- |
| **Runde Fensterecken** | `MainFrame` ist eine `CanvasGroup` mit `UICorner 12` — **nie** `Frame + ClipsDescendants`, denn `ClipsDescendants` ignoriert `UICorner` und die flush Sidebar ragt eckig heraus. `WindowRoot` bekommt ebenfalls `UICorner 12`, damit der Schatten der runden Form folgt. | `src/Components/Window.lua` |
| **Specular Rim** | Rim-`UIStroke` sitzt auf einem inneren `SpecularRim`-Frame (`1px` Inset, Radius `11` = konzentrisch), nicht auf der CanvasGroup selbst (Border-Stroke würde weggeclippt). | `src/Components/Window.lua` |
| **Minimize** | Fenster schrumpft (`UIScale 1 → 0.22`), fadet (`GroupTransparency 0 → 1`), Schatten fadet und fliegt zur Restore-Pill oben mittig (Preset `WindowMinimize`, `0.30s Quart In`). Danach poppt die Pill auf (`UIScale 0.6 → 1`, `PillPop`). | `src/Components/Window.lua` |
| **Restore** | Umgekehrt aus der Pill heraus zur gemerkten Position (`WindowRestore`, `0.42s Quint Out`). Unterbrechbar über `_animToken`; Drag ist während der Animation gesperrt. Öffentliche API: `Window:Minimize()`, `Window:Restore()`, `Window:Toggle()`. | `src/Components/Window.lua` |
| **Sidebar-Rows** | `28px`, ein einziges Font-Gewicht (`GothamMedium`) für alle Zustände (kein Breiten-Sprung), Active-Pill + Textfarbe werden mit `Fast` animiert, Hover nur ein Hauch (`SidebarHoverTrans`-Token, `0.80–0.86`) statt grauer Zweit-Selektion. | `src/Components/Tab.lua`, `src/Themes/Themes.lua` |
| **Hintergrund-Blur** | Default **an**. Eigener `BlurEffect` `AppleGlassUI_BackdropBlur` in `Lighting`, weich per `Gentle` ein-/ausgeblendet; Stärke nach Quality: High `14`, Medium `8`, Low/Off `0`. Beim Minimieren auf `0` und deaktiviert, bei Unload/Hot-Reload zerstört. | `src/Glass/GlassSurface.lua` |

---

Zurück zur [[00_Home|Vault-Startseite]] · Weiter zu [[02_Changelog_And_Notes|Changelog]]
