---
title: Navigation & Layout Components
tags: [components, tabs, sections, layout, scroll]
---

# 02 — Navigation & Layout-Container

Zurück zu [[00_Home]] | Vorherig: [[01_Window_And_Chrome]] | Weiter zu [[03_Interactive_Elements]]

---

## 1. Sidebar Tabs & Gruppen

- **Tab-Eintrag (`34 px` Höhe):**
  - Links: `16x16` Icon (SF-Symbol/Lucide Stil), `Gap = 10 px`, Titel (`TabTitle`, `13 px`).
  - Optional rechts: Badge-Chip (z. B. `"Beta"`, `"2"`).
  - **Aktiver Zustand:** Die gleitende Glass-Pill (`ActiveTabPill`) ruht darunter mit leicht erhöhter Füllung + feinem linken Accent-Strich (`3x16 px`, abgerundet) oder weichem Apple-Selection-Tint.
- **Tab-Gruppen (`AddTabCategory` / `AddDivider`):**
  - Kleine gedimmte Überschrift (`11 px`, z. B. `"FARMING"`, `"SETTINGS"`) oder `1 px` `StrokeSubtle`-Trennlinie in der Sidebar.

---

## 2. Glass Cards (`Section`) & Collapsible Accordions

Jeder Tab enthält beliebig viele **Sections**, dargestellt als erhabene Glass Cards (**Layer 2**):
- Header oberhalb oder oben im Card-Kopf (`12 px` SemiBold).
- Optional **`Collapsible = true`**: Klick auf Header rotiert ein kleines Chevron-Icon (`0° ↔ 90°`) und animiert die Card-Höhe geschmeidig über `AutomaticSize` / `Tween`.
- Optional **`Icon` & `RightBadge`** im Section-Header.

---

## 3. Erweiterte Layout-Bausteine

| Komponente | Beschreibung |
| :--- | :--- |
| **`SegmentedControl`** | Apple iOS/macOS Pill-Umschalter (`{ "Owner", "Helper" }` oder `{ "Tiki", "Hydra" }`) mit gleitender weißer/glasiger Auswahl-Pill |
| **`SplitRow` / `Columns`** | 2-Spalten-Layout innerhalb eines Tabs (links/rechts Cards nebeneinander auf breiten Fenstern, automatisch gestapelt auf schmalen Viewports) |
| **`GroupRow`** | Horizontale Gruppe für kompakte Controls nebeneinander (z. B. 2 Buttons `"Save"` / `"Load"` in einer Zeile) |
| **`ScrollBar` (macOS Style)** | `ScrollBarThickness = 3 px`, abgerundete Pill, `ScrollBarImageTransparency` im Ruhezustand `0.88`, auf Hover/Scroll `0.35` |
| **Global Search Filter** | Filtert live über alle Tabs & Sections hinweg nach Titel/Beschreibung/Flag und markiert Treffer |
