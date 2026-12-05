---
tags:
  - design
  - macos
  - shadow
  - notifications
  - minimize
  - accents
status: implemented
---

# 10 — Native UIShadow, Scale-to-Pill Minimize, macOS Notifications & Accent Colors

> Verfeinerung von Tiefe, Motion, System-Benachrichtigungen und nativer Akzentfarb-Steuerung nach macOS Sonoma / Sequoia.

---

## 1. Native `UIShadow` statt harter Frame-Ringe ([GlassSurface.lua](../../src/Glass/GlassSurface.lua))

- **Problem:** Gestapelte halbdurchsichtige `Frame`-Halos erzeugten sichtbare dunkle Ringe rund um abgerundete Fenster.
- **Lösung (`GlassSurface.AddShadow`):**
  - Nutzt nativ Roblox **`Instance.new("UIShadow")`** (`BlurRadius`, `Offset`, `Color`, theme-abhängige `Transparency`), sodass ein weicher Gauß-Schatten sauber den `12px` / `16px` / `8px` `UICorner`-Radien folgt (`WindowRoot`, `DropdownPopover`, `ToastCard`, `RestorePill`).
  - Falls ein Client `UIShadow` nicht unterstützt, greift automatisch ein 9-Slice-`ImageLabel`-Fallback (`rbxassetid://6015897843`).

---

## 2. Apple Scale-to-Pill Minimize & Restore ([Window.lua](../../src/Components/Window.lua))

- **`WindowRoot` (`AnchorPoint = 0.5, 0.5`) + `UIScale` + `CanvasGroup` (`MainFrame`):**
  - Beim Minimieren (`Window:Minimize()`) gleitet das Fenster weich in die Zielposition der oberen Pill (`pillTargetPosition`), skaliert auf `0.22`, fadet `GroupTransparency -> 1` und blendet `MacShadow` aus (`WindowMinimize`-Preset); danach erscheint die obere `RestorePill` mit sanftem `PillPop`.
  - Beim Wiederherstellen (`Window:Restore()`) startet das Fenster aus der Pill-Position zurück an seine vorher gemerkte Position (`_restorePos`).

---

## 3. 1:1 macOS Top-Right Notification Banners ([Notification.lua](../../src/Components/Notification.lua))

- **Position & Layout:** Oben rechts (`AnchorPoint = 1, 0`, unterhalb Topbar-Inset, `352px` breit, `16px` CornerRadius, nativer `UIShadow`).
- **Aufbau:**
  - Links `36×36px` Squircle App-Badge (`Radius = 9`) mit rein-geometrischem `Icons.Bell`.
  - Titel (`13px Bold`), Body (`12px`, dynamisch per `TextService:GetTextSize` vermessen) und rechts oben `"now"`-Zeitstempel.
  - **Hover-Interaktion:** Beim Hovern verschwindet `"now"`, ein kreisförmiger `18×18px` Close-Button (`Icons.Close`) erscheint und der Auto-Dismiss-Countdown pausiert automatisch.
  - **GPU Render Fix:** Standard-`Frame` als Wrapper statt initial `0px`-`CanvasGroup`, damit Roblox das Banner auf jedem Frame zuverlässig zeichnet.

---

## 4. Native macOS Accent Colors ([Themes.lua](../../src/Themes/Themes.lua), [AccentPicker.lua](../../src/Elements/AccentPicker.lua))

- Unter **Appearance -> Accent Color** stehen **6 System-Swatches** bereit:
  - `Graphite` (Standard, rein monochrom)
  - `Blue`, `Green`, `Purple`, `Orange`, `Red` (jeweils kalibriert für Dark & Light Themes)
- Wechselt dynamisch aktive Sidebar-Selection (`SidebarActiveBg`), Toggles (`ToggleOnBg`) und Checkboxes (`CheckboxCheckedBg`) sowie über `Library:SetAccent(name)` oder `Section:AddAccentPicker(...)`.

---

Zurück zur [[00_Home|Vault-Startseite]] · Weiter zu [[02_Changelog_And_Notes|Changelog]]
