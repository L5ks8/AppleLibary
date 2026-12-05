---
title: Dialogs, Steppers, Linear Sliders, Pickers & Multi-Column Splits
tags: [design, dialog, stepper, slider, picker, split, scroll-isolation]
created: 2026-12-05
---

# 13 — Dialogs, Steppers, Linear Sliders, Pickers & Split-Layouts

Zurück zu [[00_Home]] | Vorherig: [[12_Keybind_Input_Segmented_ColorPicker_And_Inline_Accessories]] | Weiter zu [[14_Action_Notifications_LiveActivities_Snippets_And_Pointers]]

---

## 1. Modal Confirm Sheets (`src/Components/Dialog.lua`)
- **API:** `Window:Dialog(cfg)` / `Window:CloseDialog(immediate)`
- **Aufbau:** Zentrierte Glass-Sheet über `MainFrame` mit halbtransparentem Modal-Scrim, optionalem `Icon` (`Warning`, `Destructive`, `Info`, `Success`), Titel, Wrapped-Content und bis zu 3 Aktionsbuttons (`Primary`/`Accent` = macOS Blue `ToggleOnBg`, `Destructive` = System Red, `Secondary` = `ControlBg`).
- **Verhalten:** Schließt per Button-Klick, `Esc` oder optional Backdrop-Klick.

---

## 2. macOS Stepper (`src/Elements/Stepper.lua`)
- **API:** `Section:AddStepper(flag, cfg)`
- **Aufbau:** Rechtsbündiges `ValuePill`-Badge (`Prefix` / `Rounding` / `Suffix`) + gekapseltes `[ - | + ]`-Capsule (`24px` Höhe, `Radius = 6`, vertikale `1px`-Hairline in der Mitte).
- **Details:** Konzentrische `HoverFill`-Layer (`Radius = 5`), Hold-to-Repeat (`0.38s` Initial-Delay → schneller Tick) und saubere Min/Max/Step-Klemmung.

---

## 3. Linear & Capsule Sliders (`src/Elements/Slider.lua`)
- **Zwei Modi (`Style`):**
  - **`Linear`** (macOS System Settings): `4px` dünner Track, optionale `TickMarks = true` (Punkte entlang des Tracks), runder weißer Knob (`KnobColor`) und blaue Füllspur (`ToggleOnBg`: `0, 122, 255` Light / `10, 132, 255` Dark; optional `"Monochrome"`).
  - **`Capsule`**: breiter Control-Center Balken mit Wert-Anzeige und Rund-Knob.
- **Drag-Lock:** Während ein Slider gezogen wird, sperrt `Window.WindowDragLocked = true` versehentliches Fenster-Verschieben.

---

## 4. Apple Date / Time / Wheel Pickers (`src/Elements/Picker.lua`)
- **Modi & Stile:**
  - `Section:AddDatePicker` / `AddTimePicker` / `AddWheelPicker` / `AddPicker`
  - **`Style`:** `"Compact"` (Pill öffnet schwebendes opakes `PickerPopover` auf `OverlayLayer`), `"Inline"` (eingebetteter Monochrom-Kalender mit Toggle), `"Wheels"` (1–N drehbare macOS-Drum-Spalten).
  - **Popups deckend:** `PickerPopover` (`BackgroundTransparency = 0`, `PopoverBg`, `Hairline`-Stroke `0.28`, tiefer Schlagschatten) überlappt ohne Durchscheinen.
  - **Smooth Wheel Inertia:** 7-Slot-Drum (`-3..+3`) mit `RunService.RenderStepped` exponentiellem Ausgleiten (`scrollPhase`), Klick auf Nachbar-Slots, Touch/Mouse-Drag und `MouseWheel`.

### Scroll-Isolation & Koordinaten-Präzision (Gelöste Fallstricke)
1. **Unendlicher `WheelScrollSink` (`InstanceUtil.CreateWheelSink` in `src/Utils/Instance.lua`):**
   Ein unsichtbarer `ScrollingFrame`-Wrapper mit `CanvasSize = 20000` und Ruheposition `CanvasPosition = 10000` setzt `SinkContent` synchron auf denselben Y-Offset zurück (`CanvasSize` strikt vor `CanvasPosition` zuweisen, da `pairs(props)` sonst `CanvasPosition` auf `0` klemmt!). Dadurch konsumiert Roblox jedes `MouseWheel`-Event als verarbeitet – **kein Kamera-Zoom im Spiel** und **kein Durchscrollen**.
2. **Zentrales Window-Scroll-Lock (`Window:PushScrollLock` / `PopScrollLock`):**
   Bei geöffnetem Popover (`SetActivePopover`) oder gehoverten Inline-Wheels werden `NavList`, `ResultsList` und alle `Tab.Page`-`ScrollingFrame`s auf `ScrollingEnabled = false` geschaltet sowie `MouseWheel` über `ContextActionService` (`"AppleGlassUI_WheelLock"`, beim Zerstören der `ScreenGui` sauber entbunden) abgefangen.
3. **Popup-vs-Background Isolation (`isWheelInteractive`):**
   Hintergrund-Inline-Wheels ignorieren Mausrad, Drag und Klicks komplett, solange `win._activePopoverCloser ~= nil` oder `win._activeDialog ~= nil` aktiv ist (verhindert gleichzeitiges Scrollen bei überlappenden Wheels).
4. **Exakter `IgnoreGuiInset`-Hitbox-Check:**
   `ScreenGui` hat mit `IgnoreGuiInset = true` unter aktuellem Roblox `AbsolutePosition = {0, -58}`, während `UserInputService:GetMouseLocation()` ab `{0, 0}` zählt. Die Hitbox-Umrechnung `mp = gm + winGui.AbsolutePosition - (IgnoreGuiInset and Vector2.zero or GuiService:GetGuiInset())` kombiniert mit `WheelsBody`-Außenkanten verhindert den 58px-Versatz und gibt volle Kanten-zu-Kante-Scrollfläche.

---

## 5. Multi-Column Split Rows (`Section:AddSplit` / `AddColumns` / `AddRow`)
- **API:** `Section:AddSplit(2..4)` (oder `{ Count = 2, Weights = { 1, 1 } }`)
- **Verhalten:** Teilt eine Row in 2–4 Spalten mit dynamischer Höhen-Synchronisation (`AbsoluteContentSize`) und vertikalen `1px`-Hairline-Trennern; alle Child-Controls registrieren sich weiterhin sauber in `Library.Options[flag]` und der globalen Sidebar-Suche.
