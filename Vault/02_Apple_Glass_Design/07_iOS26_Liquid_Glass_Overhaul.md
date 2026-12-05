---
tags:
  - design
  - ios26
  - liquid-glass
  - architecture
  - fixes
status: implemented
---

# 07 — Apple iOS 26 / macOS 26 Liquid Glass Overhaul & Overlap Fixes

> Technische Dokumentation aller Layout-Fixes und visuellen Verfeinerungen auf Basis von Apple HIG / WWDC25 (iOS 26 & macOS 26 Tahoe).

---

## 1. Behobene Roblox-Layout- & Overlap-Bugs

### A. Verbot verschachtelter `AutomaticSize` in `ScrollingFrame`s
- **Problem:** Verschachtelte `AutomaticSize = Enum.AutomaticSize.Y` Section-Cards in einer `AutomaticCanvasSize = Y` `ScrollingFrame` führen in Roblox zu verspäteten Größen-Updates und sichtbaren Überlappungen zwischen Sections und Elementen.
- **Lösung ([Section.lua](../../src/Components/Section.lua), [Tab.lua](../../src/Components/Tab.lua), [Paragraph.lua](../../src/Elements/Paragraph.lua)):**
  - `Section.Container` nutzt `AutomaticSize = Enum.AutomaticSize.None` und berechnet `card.Size` deterministisch aus `UIListLayout.AbsoluteContentSize.Y + PAD_TOP + PAD_BOTTOM`.
  - `Tab.Page` nutzt `AutomaticCanvasSize = Enum.AutomaticSize.None` und synchronisiert `CanvasSize` explizit auf `PageList.AbsoluteContentSize.Y + 26`.
  - `Paragraph` misst gewrappten Text explizit über `TextService:GetTextSize(...)` statt `AutomaticSize`.

### B. `IgnoreGuiInset`-sichere Dropdown-Popovers
- **Problem:** Bei `ScreenGui.IgnoreGuiInset = true` weicht `row.AbsolutePosition` bei aktivem Topbar-Inset um `36–58px` ab, wodurch Popovers direkt über die eigene Trigger-Row gespawnt sind.
- **Lösung ([Dropdown.lua](../../src/Elements/Dropdown.lua)):**
  - Alle Popover-Koordinaten werden relativ zu `OverlayLayer.AbsolutePosition` berechnet (`rowPos - overlay.AbsolutePosition`), völlig unabhängig von ScreenGui-Inset oder Bildschirmauflösung.
  - Zusätzlich verhindert eine globale `Window:CloseActivePopover()`-Registry, dass mehrere Popovers gleichzeitig offen bleiben oder beim Tab-Wechsel / Scrollen / Dragging hängen bleiben.

### C. Feste Pixelbreiten statt kollidierender X-Scales
- Beschreibungstexte in Dropdowns und Buttons überlappen niemals mehr mit rechten Value-Pills: Links wird `100% - (pillWidth + 18px)` exakt per Offset abgezogen (`textCut`).

### D. Pure-Geometry Icons statt fragilem Unicode
- Neue Vektor-Helfer in [Utils/Icons.lua](../../src/Utils/Icons.lua) zeichnen `Chevron`, `ArrowRight`, `Checkmark`, `Search`, `Close` und `Minus` aus abgerundeten `Frame`-Primitiven — niemals fehlende Fonts/Tofu-Boxen (`□`).

---

## 2. iOS 26 / macOS 26 Design-Details

- **Floating Inset Sidebar:** `10px` Abstand zum äußeren Fenster (`22px` Außenradius -> `14px` Sidebar-Radius nach `R_inner = max(0, R_outer - Margin)`), integrierte Kapsel-Suchleiste (`Search tabs...`), rundes Avatar-Profil und Kapsel-Footer (`Cycle Theme` + Minimize-Icon).
- **Diagonale Specular Rim Highlights:** `Rotation = 45` `UIGradient` auf `UIStroke` + 3-lagige weiche Drop-Shadows (`GlassSurface.AddShadow`) für echte räumliche Tiefe.
- **Welt-Blur standardmäßig AUS:** `WorldBlur = false` per Default verhindert ungewolltes Verschwimmen der 3D-Spielwelt hinter dem UI (optional umschaltbar im Tab *Appearance*).
- **Elongated iOS 26 Pill Switch & Chunky Control Center Sliders:** `52×28px` Switch mit verlängertem `28×22px` Thumb in `#30D158` sowie `38–42px` hohe abgerundete Liquid-Glass-Slider mit isoliertem Value-Badge rechts.

---

Zurück zur [[00_Home|Vault-Startseite]] · Weiter zu [[02_Changelog_And_Notes|Changelog]]
