---
title: Action Notifications, Live Activities, Snippets, Primary Buttons & macOS Pointers
tags: [design, notifications, live-activities, snippets, pointers, apple-hig, buttons]
created: 2026-12-05
---

# 14 — Action Notifications, Live Activities, Snippets & macOS Pointers

Zurück zu [[00_Home]] | Vorherig: [[13_Dialogs_Steppers_LinearSliders_Pickers_And_SplitLayouts]]

Umgesetzt auf Basis der offiziellen Apple Human Interface Guidelines für **Notifications**, **Live Activities**, **Snippets** und **Pointing Devices**.

---

## 1. Notifications, Live Activities & Snippets (`src/Components/Notification.lua`)

- **Monochrome Klarheit (bereinigt nach Live-Feedback):**
  - **Icons:** Alle Leading-Icons (`Bell`, `Warning`, `Info`, `Checkmark`, `Activity`, `Search` in `Utils/Icons.lua`) rendern einheitlich monochrom in `theme.TextPrimary` (kein Gelb/Blau/Grün im Icon-Badge).
  - **Oben rechts:** Kein farbiges Status-/Pill-Feld (`TrailingPill`), sondern nur schlichter `Timestamp` (`"now"` oder plain Timer `00:12` bei `Timer = true`) bzw. `CloseButton` bei Hover.
  - **Kein Status-Streifen:** Bewusst ohne Status-Pill-Zeile innerhalb der Karte.
  - **Maximal 2 Buttons:** Jede Notification unterstützt `1–2` Buttons nebeneinander (`math.min(#btns, 2)`):
    - `"Primary"` / `"Accent"`: macOS Blue (`ToggleOnBg`) mit weißem Text
    - `"Default"`: `ControlBg` + `Hairline`-Stroke
    - `"Destructive"`: `ControlBg` + System Red (`255, 69, 58`)
- **Interaktionen pro Button:**
  - `Enable` (Flag direkt einschalten), `Navigate` / `Target` / `Tab` (Tab öffnen + Control markieren), `Callback(handle, btn)`, `KeepOpen`.
  - Hover auf Karte oder Buttons pausiert automatisch den Countdown (`syncHover`).
- **Live Activities (`Window:LiveActivity` / `Library:LiveActivity`):**
  - Persistent (`Duration = 0`), Deduplizierung über `Id` (Updates aktualisieren die laufende Karte in-place ohne Stapeln), animierte Progress-Bar (`Progress`, `ProgressLeft`, `ProgressRight`), mitlaufender `Timer` sowie `handle:Update()`, `handle:SetProgress()` und `handle:End()`.
- **Deep-Link & Requirement-Guidance (`Window:NavigateTo` & `Window:RequireSetting`):**
  - `Window:NavigateTo(target)` findet Flags (`_flagTargets` via `Section:_registerOption`), Titel, Row-Instanzen oder Tab-Namen, stellt ein minimiertes Fenster wieder her (`Restore()`), wechselt den Tab, scrollt hin und startet `SearchRowHighlight`.
  - `Window:RequireSetting(cfg)` prüft ob eine benötigte Option aktiv ist; falls nicht, erscheint eine kompakte Snippet-Notification mit **„Enable Now“** und **„Show Setting“** (direkter Sprung zur fehlenden Einstellung).

---

## 2. Primary Buttons Theme-Fix (`Button.lua` & `Dialog.lua`)
- **Problem:** Im Light Mode (`MacBookWhite` / `MacBookGrey`) nutzten `Button` (`Style = "Primary"`) und `Dialog` (`Primary`) bisher `PillPrimaryBg` (`RGB 40, 40, 44`), sodass `Apply` & `Run` dunkel/schwarz aussahen.
- **Fix:** `Primary`- und `Accent`-Buttons binden jetzt an `ToggleOnBg` (Apple Blue `0, 122, 255` Light / `10, 132, 255` Dark) mit weißem Text (`255, 255, 255`). `PillPrimaryBg` bleibt gezielt für den monochromen Kalender-Kreis in `Picker.lua`.

---

## 3. Apple macOS Pointer System (`src/Utils/Pointer.lua`)
- **Theme-adaptive Creator Hub `@2x` Spezial-Cursor (alle per `PreloadAsync` geladen + `rbxthumb://`-Fallback, `34–40px` Größe):**
  - **Standard-Pointer (`Default`):** Nutzt gezielt den nativen **Roblox Standard-Cursor** (`MouseIconEnabled = true`) auf neutralen Flächen, damit nur interaktive Spezial-Zustände überblenden.
  - **Dark vs. Light Mode:** Im **Dark Mode** (`MacBookDark`, `MacBookBlack`) nutzen `IBeam`, `Crosshair` und `Disappearing` die **Solid-White**-Assets, im **Light Mode** (`MacBookWhite`, `MacBookGrey`) die **dunkel gefüllten / weiß umrandeten** Assets (`Pointer.SetLightMode(theme.IsLight)`). `PointingHand`, `OpenHand` & `ClosedHand` tragen auf beiden Modi eine weiße Füllung mit dunklem Rand.

| Pointer-Typ | Größe | Dark Image (Decal → Image) | Light Image (Decal → Image) | Einsatzort |
| :--- | :--- | :--- | :--- | :--- |
| **`Default`** | Nativ | Roblox Standard-Cursor | Roblox Standard-Cursor | Fensterflächen, Popups, Dialoge, Toasts |
| **`PointingHand`** | `38×38` | `86106734558721` → `97095486150721` | `86106734558721` → `97095486150721` | Buttons, Toggles, Checkboxes, Tabs, Dropdowns, Picker-Pills, Traffic Lights |
| **`OpenHand`** | `38×38` | `130877802724091` → `115567332843280` | `130877802724091` → `115567332843280` | Titlebar/Drag-Bar, Slider, Picker-Wheels, Hue/Alpha-Bars (Hover) |
| **`ClosedHand`** | `36×36` | `123522601687931` → `71670544754732` | `123522601687931` → `71670544754732` | Aktiv während Dragging von Window, Slider oder Wheels |
| **`IBeam`** | `36×36` | `100269176032261` → `100198674007590` | `107161185736754` → `81535770602642` | Sidebar-Suche, `Input`-Felder, Dropdown-Suche, Hex-Box |
| **`Crosshair`** | `34×34` | `81344339903452` → `71757030577518` | `75031354600767` → `95462472020429` | `ColorPicker` HSV `SVCanvas` |
| **`Disappearing`** | `40×40` | `125509469256546` → `115349950364538` | `94141545049837` → `119837220039681` | Clear-Buttons (`SidebarSearch` `×`, `Input` `×`) |

- **Sichere Isolation:** `PointerLayer` (`ZIndex = 9990`, Cursor `9999`, `Active = false`) blendet `UserInputService.MouseIconEnabled = false` nur ein, wenn `MouseBehavior == Default` ist und der Mauszeiger über einer registrierten UI-Surface (`WindowRoot`, `RestorePill`, offene Popups/Dialoge/Toasts) liegt. Beim Verlassen oder Unload wird der normale Game-Cursor sofort wiederhergestellt; abschaltbar über `Window:SetPointersEnabled(false)` / `Library:SetPointersEnabled(false)`.
