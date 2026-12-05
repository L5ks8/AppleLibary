---
title: Typography, Spacing & Concentric Radii
tags: [design, typography, spacing, corner-radius]
---

# 04 — Typografie, Grid & Konzentrische Radien

Zurück zu [[00_Home]] | Vorherig: [[03_Color_And_Themes]] | Weiter zu [[05_Motion_And_Springs]]

Nichts lässt ein UI professioneller wirken als exakte Abstände und **konzentrische Eckenradien** (Apple-Standard).

---

## 1. Das 4px / 8px Spacing-System

| Verwendung | Wert |
| :--- | :--- |
| Äußerer Window-Rand (`WindowPadding`) | `12 px` |
| Abstand zwischen Glass-Cards (`SectionGap`) | `10 px` |
| Innenabstand innerhalb einer Card (`CardPadding`) | `10 px` |
| Abstand zwischen Elementen in einer Card (`ElementGap`) | `6 px` |
| Standard-Höhe einer einzeiligen Zeile (`RowHeight`) | `36 px` (Touch/Mobile `40 px`) |
| Sidebar-Breite (Desktop / Compact) | `168 px` / `142 px` |
| Titlebar / Top-Chrome Höhe | `42 px` |

---

## 2. Konzentrische `UICorner`-Mathematik

Wenn ein inneres Element in einem abgerundeten Container mit Abstand `P` sitzt, gilt nach Apple HIG:

$$R_{\text{inner}} = \max(4,\; R_{\text{outer}} - P)$$

| Element | `CornerRadius` |
| :--- | :--- |
| Äußeres `Window` | `14 px` |
| Inneres `Sidebar` Active Pill (`Padding = 6`) | `8 px` |
| `Section` Glass Card | `10 px` |
| Interaktives Element (`Button` / `Input` / `Dropdown` in Card, `Padding = 4–6`) | `6 px` |
| `Toggle` Pill-Track (`Height = 20`) | `UDim.new(1, 0)` (Vollkreis) |
| `Toggle` Thumb (`16x16`) | `UDim.new(1, 0)` (Vollkreis) |
| `Toast` Notification Card | `12 px` |
| `Modal` Sheet | `14 px` |

---

## 3. Typografie-Skala & Roblox Font-Mapping

In Roblox liefert `BuilderSans` (bzw. `Font.fromEnum(Enum.Font.GothamMedium)` / `Enum.Font.BuilderSansMedium` mit Fallback) die beste visuelle Nähe zu Apples **SF Pro Display / SF Pro Text**:

| Rolle | Font-Gewicht | Größe | Text-Transp. | Einsatz |
| :--- | :--- | :--- | :--- | :--- |
| `WindowTitle` | SemiBold / Bold | `14 px` | `0.00` | Window-Titel links neben/unter Traffic Lights |
| `TabTitle` | Medium | `13 px` | `0.00` (aktiv) / `0.25` (inaktiv) | Sidebar-Navigation |
| `SectionHeader` | SemiBold | `12 px` | `0.30` (leicht gedimmt, Uppercase optional) | Card-Überschrift über Section |
| `ElementTitle` | Medium | `13 px` | `0.00` | Label von Toggle, Slider, Button, Dropdown |
| `ElementDesc` | Regular | `11 px` | `0.38` | Untertitel / Hilfetext unter dem Label |
| `ValueBadge` | Medium / Tabular | `12 px` | `0.15` | Slider-Wert, Keybind-Chip, Dropdown-Auswahl |
| `CodeMono` | `RobotoMono` | `12 px` | `0.05` | CodeBlock & Debug-Logs |

> [!TIP] Lesbarkeit über Glass
> Auf transluzentem Hintergrund darf kleiner Beschreibungstext (`ElementDesc`) nie zu transparent sein — `TextSecondary` nutzt mindestens `68–75%` Kontrast zur Card-Grundfarbe, sodass Text auch vor hellem Himmel oder weißem Wasser in Blox Fruits scharf bleibt.
