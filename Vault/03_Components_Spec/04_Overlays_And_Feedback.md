---
title: Overlays, Notifications, Modals & Tooltips
tags: [components, notifications, modal, tooltip, context-menu]
---

# 04 — Overlays, Notifications & Feedback-Systeme

Zurück zu [[00_Home]] | Vorherig: [[03_Interactive_Elements]] | Weiter zu [[01_Public_API_Design]]

Alle schwebenden Ebenen leben in einem eigenen `OverlayScreenGui` (bzw. obersten `ZIndex`-Layer im Library-`ScreenGui`), damit sie **niemals** von `ScrollingFrame`-Grenzen abgeschnitten werden.

---

## 1. macOS Notifications, Live Activities & Snippets (`Notification.lua`)

> **Aktueller Stand (implementiert, siehe auch [[14_Action_Notifications_LiveActivities_Snippets_And_Pointers]]):** `src/Components/Notification.lua`.

| Aspekt | Wert |
|---|---|
| Position | **Oben rechts**, `18 px` vom Rand, Top = `max(GuiInset, TopbarInset, 58) + 12` (unter der Roblox-Topbar) |
| Stack | Neueste **oben**, ältere rutschen nach unten (`LayoutOrder = -n`), max. `Notification.MaxVisible = 5`; `LiveActivity`-Karten sind gegen automatisches Verdrängen geschützt |
| Card | `356 px` breit, Höhe dynamisch (`TextService`, max. `340 px`), opakes `PopoverBg` (`0.04`), Radius `16`, `Hairline`-Stroke (`0.52`), `UIShadow`, optional `Subtitle` unter/über Title |
| Icons | Leading `36×36` Squircle-Badge (`Radius = 9`) mit rein-geometrischen **weißen monochromen** Icons (`Bell`, `Warning`, `Info`, `Check`, `Activity`/`Bolt`, `Search` in `TextPrimary`) |
| Oben rechts | Nur dezenter monotoner `Timestamp` (`"now"` oder plain Timer `MM:SS` bei `Timer = true`) — bei Hover erscheint der `18×18` Circular-Close-Button (`×`) und pausiert den Countdown |
| Action-Buttons | Bis zu **2** nebeneinander (`1` Zeile, `28px` Höhe, `Radius = 8`): `"Primary"`/`"Accent"` (`ToggleOnBg` Blue), `"Default"` (`ControlBg`), `"Destructive"` (System Red). Unterstützen `Enable`, `Navigate`/`Target`/`Tab`, `Callback`, `KeepOpen` |
| Live Activity | `Window:LiveActivity(cfg)` / `Library:LiveActivity(cfg)` — persistent (`Duration = 0`), Deduplizierung per `Id`, animierte Progress-Bar (`Progress`, `ProgressLeft`, `ProgressRight`), In-Place `Update`, `SetProgress`, `End` |
| Snippets & Navigation | `Window:Snippet(cfg)`, `Window:NavigateTo(target)` (restauriert minimiertes Fenster, wechselt Tab, scrollt & pulst `SearchRowHighlight`) und `Window:RequireSetting(cfg)` (prüft Pflicht-Flag und bietet „Enable Now“ + „Show Setting“) |

---

## 2. Modal Dialogs / Confirmation Sheets (`Window:Dialog`)

- **Implementiert in `src/Components/Dialog.lua`:** Dimmt das Fenster mit Modal-Scrim, zentrierte Glass-Sheet mit optionalem Badge-Icon (`Warning`, `Destructive`, `Info`, `Success`), Titel, Beschreibung und bis zu 3 Buttons (`Primary`/`Accent` = Apple Blue `ToggleOnBg`, `Destructive` = System Red, `Secondary` = `ControlBg`).
- Schließt per Klick auf Action-Button, `Esc` oder optional Backdrop-Klick (`Window:CloseDialog`).

---

## 3. macOS Pointer-System (`Utils/Pointer.lua`)

- **7 Apple `@2x` macOS-Pointer** (`Default`, `PointingHand`, `OpenHand`, `ClosedHand`, `IBeam`, `Crosshair`, `Disappearing`) auf oberstem `ApplePointerLayer` (`ZIndex = 9999`), vorgeladen via `ContentProvider:PreloadAsync`.
- Automatischer Wechsel nach Ziel-Element und sicheres Zurücksetzen auf Roblox' nativen Cursor außerhalb der UI oder bei gelocktem Kameramodus. Details siehe [[14_Action_Notifications_LiveActivities_Snippets_And_Pointers]].

---

## 3. Hover Tooltips (`Element:SetTooltip(text)`)

- Erscheint erst nach `0.45s` ruhigem Hover (verhindert nerviges Aufblitzen beim schnellen Maus-Bewegen).
- Kleine frosted Pill über dem Cursor mit max. `240 px` Breite und sanftem Fade + `Scale 0.96 → 1.0`.

---

## 4. Context Menu (Rechtsklick auf Elemente)

Ermöglicht pro Element praktische Quick-Actions (ideal für Power-User):
- `"Reset to Default"`
- `"Copy Flag Name"`
- `"Bind Quick Key"` *(falls unterstützt)*

---

## 5. Mini-HUD / Floating Watermark Pill (optional)

- Kleine schwebende macOS Status-Pill oben links/rechts (z. B. `L5ks8 • Sea Beast Hunt • 60 FPS • Ping 42ms`), komplett frei über `Watermark:SetText(...)` steuerbar und unabhängig vom Minimieren des Hauptfensters ein-/ausblendbar.
