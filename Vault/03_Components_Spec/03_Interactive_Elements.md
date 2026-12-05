---
title: Interactive Elements Specification (14 Controls)
tags: [elements, toggle, slider, dropdown, input, keybind, colorpicker]
---

# 03 — Spezifikation der 14 interaktiven Elemente (`src/Elements/`)

Zurück zu [[00_Home]] | Vorherig: [[02_Navigation_And_Layout]] | Weiter zu [[04_Overlays_And_Feedback]]

Alle Elemente teilen eine gemeinsame Basisklasse (`BaseElement`):
- Gemeinsame Methoden: `:SetValue(v, silent)`, `:SetTitle(s)`, `:SetDesc(s)`, `:SetVisible(b)`, `:Lock(reason)`, `:Unlock()`, `:OnChanged(fn)`, `:Destroy()`.
- Einheitliche Row-Struktur: Links `Title` (+ optional `Desc` darunter), rechts interaktiver Control-Chip.

---

## Übersicht aller 14 Elemente

| # | Element | Apple-Optik & Interaktion | Standard-API-Wert |
| :--- | :--- | :--- | :--- |
| **1** | **Button** | Glass-Row mit Push-Button (`24px`). `"Primary"`/`"Accent"` in Apple Blue (`ToggleOnBg`) mit weißem Text in allen Themes, `"Secondary"` in `ControlBg`, `"Destructive"` mit Akzent-Stroke. | `Callback()` |
| **2** | **Toggle** | Echter macOS-Switch (`38x22` Pill): aus = rauchgraues Glas (`ToggleOffBg`), an = macOS Blue (`ToggleOnBg`) mit weißem `18x18` Thumb + optionalen Inline-Accessories (`Keybind`/`Input`/`ColorPicker`). | `boolean` |
| **3** | **Slider** | `Linear` (`4px` Track + Apple Blue `ToggleOnBg`-Fill, runder `KnobColor`, optional `TickMarks`) oder `Capsule` (Control-Center-Balken). Rechts Wert-Badge mit `Rounding`, `Min`, `Max`, `Suffix`. | `number` |
| **4** | **Dropdown** | Zeigt aktiven Wert + Chevron rechts; Klick öffnet **frosted Glass Popover** im `OverlayLayer` mit optionaler Suchleiste (`Searchable = true`), Checkmark ✓ neben gewähltem Item und `:SetValues(newList)`-Support. | `string` |
| **5** | **MultiDropdown** | Wie Dropdown, aber Checkboxes + Komma-gekürzte Tag-Anzeige rechts (`"Shark, Sea Beast +1"`). | `{ [string]: boolean }` oder `{ string }` |
| **6** | **Input** | Glass-Feld mit `1 px` Border; bei Fokus leuchtet Border in `Accent` (`1.5 px`). Unterstützt `Numeric`, `Finished` (erst bei Enter/FocusLost vs. Live), `Placeholder`, `MaxLength`, Clear-Button `×`. | `string` |
| **7** | **Keybind** | Chip rechts (`[G]`, `[RightCtrl]`, `[MB2]`); Klick startet Listen-Modus (`"..."` mit pulsierender Akzent-Kante); `Esc` löscht Bind. Modi: `"Toggle"`, `"Hold"`, `"Always"`. | `Enum.KeyCode` / `Enum.UserInputType` |
| **8** | **Colorpicker** | Kleines `24x16` abgerundetes Farbfeld rechts; Klick öffnet Glass-Popover mit HSV-Farbquadrat, Hue-Balken, optionalem Transparency-Balken, Hex-Input (`#0A84FF`) & Preset-Swatches. | `Color3` (+ optional `Transparency`) |
| **9** | **Paragraph** | Mehrzeilige Glass-Box (`AutomaticSize.Y`) mit fettem `Title`, gut lesbarem `Content`, optionalem Icon links und `:SetTitle()` / `:SetDesc()` für Live-Status-Updates. | `nil` |
| **10** | **Label** | Kompakte einzeilige Text-/Status-Anzeige (optional links/zentriert/rechts oder mit farbigem Status-Punkt ●). | `string` |
| **11** | **Divider** | `1 px` `StrokeSubtle`-Linie, optional mit zentriertem kleinem Text (`"Advanced"`). | `nil` |
| **12** | **CodeBlock** | Monospace (`RobotoMono`) Glass-Box mit Syntax-/Zeilen-Hintergrund und `"Copy"`-Button rechts oben (`setclipboard` mit Toast-Feedback `"Copied!"`). | `string` |
| **13** | **ProgressBar** | Glass-Track mit weich animierter `Accent`-Füllung (`0..100 %`), Titel links, Prozent/Text rechts. | `number` (`0..1`) |
| **14** | **ImageCard** | Abgerundete Karte mit `Image` (`rbxassetid://...`), Titel, Beschreibung & optionaler Aktion. | `nil` |
| **15** | **Stepper** | macOS `NSStepper`: `ValuePill` + gekapseltes `[ - | + ]`-Capsule mit konzentrischen Hover-Fills und Hold-Repeat. | `number` |
| **16** | **Segmented** | Horizontaler `NSSegmentedControl` mit `Spring.Snappy`-gleitendem `ActiveThumb`. | `string` |
| **17** | **Picker** | `Date`, `Time`, `DateTime` & `Columns` in `Compact` (opakes Popover), `Inline` (Kalender + Toggle) & `Wheels` (Smooth-Inertia-Drums + `WheelScrollSink`). | `{ Year, Month, Day }` / `{ Hour, Minute, Period }` / `{ string... }` |

---

## Wichtige Edge-Case-Regeln

- **Slider + Window-Drag Konflikt:** Während ein Slider gezogen wird, sperrt der Input-Controller das Fenster-Dragging (`WindowDragLocked = true`), bis `InputEnded` feuert!
- **Dropdown außerhalb Window:** Wenn ein Dropdown nahe am unteren Fensterrand liegt, klappt das Popover automatisch **nach oben** statt nach unten, und schließt sofort bei Klick außerhalb oder Tab-Wechsel.
- **Locked State (`:Lock("Captain only")`)**: Dimmt das Element auf `0.45` Sichtbarkeit, zeigt ein kleines Schloss-Icon + Begründung und blockiert versehentliche Eingaben.
