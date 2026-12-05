---
title: Keybind, Input, Segmented Control, ColorPicker & Inline Accessories
tags: [design, controls, keybind, input, segmented, colorpicker, inline]
---

# 12 — Keybind, Input, Segmented Control, ColorPicker & Inline Accessories

Zurück zu [[00_Home]] | Vorherig: [[11_Global_Settings_Search_And_Highlight]]

---

## 1. Vier neue macOS Controls

| Control | Datei | Kurzbeschreibung |
| :--- | :--- | :--- |
| **Keybind Picker** (`AddKeybind`) | `src/Elements/Keybind.lua` | macOS Keycap-Pill rechts (`RCtrl`, `E`, `MB2`, ...). Links-Klick nimmt nächste Taste auf (`Esc`/`Backspace` löscht), Rechts-Klick öffnet Modus-Popover (`Toggle` / `Hold` / `Always` / `Clear Key`). |
| **Text Input** (`AddInput`) | `src/Elements/Input.lua` | Abgerundetes Eingabefeld mit Focus-Ring, Clear-`×`-Button, `NumericOnly`-Filter, `MaxLength` und `Finished`-Modus. |
| **Segmented Control** (`AddSegmented`) | `src/Elements/Segmented.lua` | Pill-Umschalter mit weich gleitendem `ActiveThumb` (`Spring.Snappy`) für kompakte Auswahl (`Off | Low | Med | High`). Stapelt automatisch unter den Titel, falls Segmente zu breit sind. |
| **Color Picker** (`AddColorPicker`) | `src/Elements/ColorPicker.lua` | Farb-Kreis + `#RRGGBB`-Anzeige. Klick öffnet ein schwebendes `NSMenu`-Popover auf `OverlayLayer` mit HSV-Feld, Rainbow-Hue-Leiste, optionalem Alpha/Opacity-Slider und Hex-Input. |

---

## 2. Kombiniert oder einzeln in einer Row (`RightControls`)

`Toggle`, `Button` und `Checkbox` besitzen ein rechtsbündiges `RightControls`-Layout (`UIListLayout` Horizontal, `LayoutOrder`), dessen Breite dynamisch die maximale Textbreite von Titel & Beschreibung synchronisiert (`Overlaps = 0`).

Dadurch lässt sich jedes Control **entweder einzeln** (`Section:AddKeybind`, `Section:AddInput`, `Section:AddColorPicker`) **oder direkt kombiniert in einer einzigen Row** nutzen:

```lua
-- Per Config direkt beim Erstellen:
Section:AddToggle("AutoSync", {
	Title = "Automatic Sync",
	Keybind = Enum.KeyCode.F, -- schaltet den Toggle direkt per Taste F ein/aus
})

Section:AddButton({
	Title = "Teleport to Player",
	ActionText = "Go",
	Input = { Placeholder = "Player...", Width = 104 },
	Callback = function(playerName) ... end,
})

-- Oder flexibel per Chaining danach:
local speedToggle = Section:AddToggle("Speed", { Title = "Custom Speed" })
speedToggle:AddInput("SpeedVal", { Default = "50", NumericOnly = true })
speedToggle:AddKeybind("SpeedKey", { Default = Enum.KeyCode.V, Mode = "Hold" })
```

---

## 3. Farb-Disziplin & Such-Integration

- Alle neuen Widgets bleiben im reinen macOS-Monochrom-Stil; ausschließlich eingeschaltete **Toggles** tragen macOS-Blau (`10, 132, 255` bzw. `0, 122, 255`).
- Alle vier eigenständigen Controls registrieren sich automatisch über `Section:AttachRow` für die globale Sidebar-Suche.
