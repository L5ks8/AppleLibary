---
title: Global Settings Search Results, Navigation & Target-Row Highlight
tags: [design, search, richtext, navigation, highlight]
---

# 11 — Global Settings Search Results, Navigation & Highlight

Zurück zu [[00_Home]] | Vorherig: [[10_UIShadow_Minimize_Notifications_And_Accents]]

---

## 1. Konzept & Referenz-Layout

Beim Tippen in das Sidebar-Suchfeld (`TabSearchBox`) wechselt die Sidebar nahtlos von der Profil-/Tab-Liste in eine globale **Search Results (N)**-Ansicht über *alle* Tabs, Sections und Controls:

1. **Suchleiste (`SidebarSearch`):**
   - Links: Suchlupe (`Icons.Search`), mittig Suchfeld, rechts ein ein-/ausgeblendeter `×`-Clear-Button (`ClearSearchBtn`), plus sanfter Fokus-Rahmen (`Accent` bzw. `TextSecondary` in `Graphite`).
2. **Ergebnisliste (`SearchResultsPanel`):**
   - Header `Search Results (N)` direkt unterhalb der Suchleiste (`Y = 86`).
   - Scrollbare Ergebnis-Karten mit `AutomaticCanvasSize = None` + exakter `TextService:GetTextSize`-Höhenberechnung (`Overlaps = 0`).
   - Pro Karte:
     - Führender Indikator-Punkt (`14×14px` Kreis mit `5×5px` zentriertem Punkt)
     - Fetter **Setting-Titel** (`12px GothamBold`, max. 2 Zeilen) mit RichText-Match-Highlight
     - Rechtsbündiger **Match-Score in %** (`99%` .. `48%`)
     - Optionale **Beschreibung** (`11px Gotham`, max. 2 Zeilen) mit RichText-Match-Highlight
     - Gedimmter **Tab-/Kategorie-Footer** (`10.5px GothamMedium`)
3. **Klick-to-Navigate + Scroll + Target-Row Highlight (`Window:NavigateToSearchItem`):**
   - Wählt den passenden Tab (`Window:SelectTab`), synchronisiert die `ScrollingFrame`-Canvas-Höhe, scrollt geschmeidig mit Quint-Out-Ease in den Zielbereich (`~35%` Viewport-Versatz) und legt einen kurz pulsierenden `SearchRowHighlight`-Rahmen über die exakte Setting-Row.

---

## 2. Automatisches Auto-Indexing (`Section:AttachRow`)

Jedes interaktive Element (`Button`, `Toggle`, `Checkbox`, `Slider`, `Dropdown`, `Paragraph`, `AccentPicker`) übergibt beim Einhängen in `Section:AttachRow(rowFrame, meta)` seine Metadaten (`Title`, `Description`, `Kind`). `Section` registriert das Control direkt bei `Window:RegisterSearchItem(...)` — ganz ohne manuelle Konfiguration pro Tab.

---

## 3. Roblox RichText Regeln (kein `<mark>`)

Roblox `TextLabel.RichText = true` unterstützt **kein** `<mark>`-Tag. `src/Utils/Search.lua` nutzt ausschließlich offiziell unterstützte Tags:

- Immer zuerst HTML-Steuerzeichen escapen (`&` → `&amp;`, `<` → `&lt;`, `>` → `&gt;`).
- Treffer sicher hervorheben mit:
  `<b><font color="#..."><stroke color="#..." thickness="...">...</stroke></font></b>`
- Substring-Treffer erhalten Vorrang (`78%–99%`); wenn kein zusammenhängender Substring vorliegt, werden geordnete Fuzzy-Subsequenzen (`48%–75%`) zeichenweise gruppiert hervorgehoben.
