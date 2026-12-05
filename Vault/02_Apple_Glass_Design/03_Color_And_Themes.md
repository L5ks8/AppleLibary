---
title: Color Tokens & Apple Glass Themes
tags: [design, themes, colors, tokens]
---

# 03 — Farb-Tokens & Themes (`src/Themes/`)

Zurück zu [[00_Home]] | Vorherig: [[02_Glass_And_Acrylic_Engine]] | Weiter zu [[04_Typography_And_Spacing]]

Kein Element in `src/Elements/` oder `src/Components/` darf jemals hartcodierte RGB-Werte verwenden (Ausnahme: die drei macOS Traffic-Lights). Alles läuft über **semantische Design-Tokens**, sodass Themes zur Laufzeit ohne UI-Neuaufbau umschalten können.

---

## Semantische Token-Liste

| Token-Name | Beschreibung |
| :--- | :--- |
| `WindowBg` / `WindowAlpha` | Basis-Rauchglas des Hauptfensters |
| `SidebarBg` / `SidebarAlpha` | Leicht abgesetzte linke Navigationsleiste |
| `CardBg` / `CardAlpha` | Hintergrund von `Section`-Containern (Glass Cards) |
| `ElementBg` / `ElementAlpha` | Ruhezustand interaktiver Zeilen (`Button`, `Toggle`, `Slider`) |
| `ElementHover` | Aufgehellter Hover-Zustand |
| `StrokeSpecularTop` / `Bottom` | Lichtkante für den vertikalen `UIStroke`-Gradienten |
| `StrokeSubtle` | Feine Trennlinien (`Divider`, innere Ränder) |
| `TextPrimary` | Hauptüberschriften & aktive Labels |
| `TextSecondary` | Beschreibungen, Subtitles, inaktive Tab-Namen |
| `TextMuted` | Platzhalter, Fußzeilen, deaktivierte Labels |
| `Accent` | System-Akzent (Toggles, Slider-Füllung, Primary CTA) |
| `AccentHover` | Hellerer Akzent bei Hover |
| `Success` / `Warning` / `Danger` | Semantische Status- & Notification-Farben |
| `ToggleOffBg` / `ThumbColor` | Inaktiver Pill-Track + weißer Toggle-Knopf |
| `OverlayBg` / `OverlayAlpha` | Dropdown-Menüs, Modals & Tooltips (dichter für Lesbarkeit!) |

---

## Konkrete Theme-Presets

### 1. `AppleGlassDark` (Standard)
- `WindowBg`: `rgb(20, 22, 28)`, `WindowAlpha = 0.22`
- `SidebarBg`: `rgb(15, 17, 23)`, `SidebarAlpha = 0.18`
- `CardBg`: `rgb(32, 35, 44)`, `CardAlpha = 0.42`
- `ElementBg`: `rgb(44, 48, 60)`, `ElementAlpha = 0.55`
- `ElementHover`: `rgb(58, 63, 78)`
- `StrokeSpecularTop`: `rgb(255, 255, 255)` (`0.72` Transp.) → `Bottom`: `rgb(255, 255, 255)` (`0.94` Transp.)
- `TextPrimary`: `rgb(245, 247, 252)`
- `TextSecondary`: `rgb(174, 180, 194)`
- `TextMuted`: `rgb(112, 118, 134)`
- `Accent`: `rgb(10, 132, 255)` (Apple macOS Dark Blue)
- `OverlayBg`: `rgb(24, 26, 34)`, `OverlayAlpha = 0.08`

### 2. `AppleGlassLight` (Frosted Daylight)
- `WindowBg`: `rgb(244, 246, 251)`, `WindowAlpha = 0.16`
- `SidebarBg`: `rgb(232, 236, 245)`, `SidebarAlpha = 0.14`
- `CardBg`: `rgb(255, 255, 255)`, `CardAlpha = 0.35`
- `ElementBg`: `rgb(248, 250, 255)`, `ElementAlpha = 0.45`
- `ElementHover`: `rgb(235, 239, 248)`
- `StrokeSpecularTop`: `rgb(255, 255, 255)` (`0.25` Transp.) → `Bottom`: `rgb(180, 190, 210)` (`0.70` Transp.)
- `TextPrimary`: `rgb(22, 24, 30)`
- `TextSecondary`: `rgb(78, 84, 98)`
- `TextMuted`: `rgb(132, 138, 152)`
- `Accent`: `rgb(0, 122, 255)` (Apple Classic Blue)
- `OverlayBg`: `rgb(250, 251, 255)`, `OverlayAlpha = 0.06`

### 3. Weitere geplante Built-in Themes
- **`VisionOSFrost`**: Kühleres Rauchsilber (`rgb(34, 38, 46)`) mit höherer Transluzenz und weicherem weißem Active-Pill-Glow (`rgb(255, 255, 255)` Akzent-Option).
- **`GraphiteMidnight`**: Ultradunkles Obsidian-Glas (`rgb(12, 13, 17)`) für maximale Lesbarkeit bei hellen Spielen/Himmel.
- **`RoseGlass`**: Dezenter warmer Apple-Rosegold-Hauch (`rgb(28, 20, 25)`, Accent `rgb(255, 55, 95)`).
- **Custom Accent Override:** Nutzer kann per `ThemeManager` jedes Theme mit eigener `AccentColor` kombinieren.
