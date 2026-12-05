---
title: Window & Chrome Specification
tags: [components, window, macos, chrome, responsive]
---

# 01 — Window, Sidebar & Chrome (`src/Components/`)

Zurück zu [[00_Home]] | Vorherig: [[05_Motion_And_Springs]] | Weiter zu [[02_Navigation_And_Layout]]

Das Hauptfenster bildet eine echte **macOS Sequoia / visionOS App** nach: ruhige zweispaltige Oberfläche links mit schmaler Glass-Sidebar, rechts mit großzügiger Content-Fläche.

---

## 1. Anatomie des Fensters

```text
+-----------------------------------------------------------------------+
|  [●] [●] [●]   App Title        |  Tab Header          [Search] [...] |  <- 42px Top Chrome
+---------------------------------+-------------------------------------+
|                                 |                                     |
|  SEARCH / FILTER (optional)     |   Glass Card Section 1              |
|                                 |   +-----------------------------+   |
|  > [Icon] Leviathan  (Active)   |   | Toggle / Slider / Dropdown  |   |
|    [Icon] Scroll & Enchant      |   +-----------------------------+   |
|    [Icon] Combat                |                                     |
|    [Icon] Misc                  |   Glass Card Section 2              |
|  ----------------------------   |   +-----------------------------+   |
|  [Avatar] L5ks8 | v1.0          |   | ...                         |   |
+---------------------------------+-------------------------------------+
|                            OverlayLayer (Dropdowns / Modals / Tooltips)
```

---

## 2. macOS Traffic Lights (Links oben in der Sidebar)

Drei `12x12` Kreise (`Gap = 8px`) an Position `(14, 15)` mit echtem Hover-Glyph (`×`, `−`, `+` erscheinen sanft auf Hover der Traffic-Light-Gruppe!):
- **Rot (`#FF5F56`):** **Close** — öffnet optionales Bestätigungs-Sheet (oder schließt sauber via `Window:Destroy()`).
- **Gelb (`#FFBD2E`):** **Minimize** — fährt Fenster per Spring auf `Scale 0.92` + `Alpha = 0` zusammen und zeigt die schwebende **Mobile/Mini Pill**.
- **Grün (`#27C93F`):** **Expand / Compact** — wechselt zwischen Standard-Fenstergröße und breiter Ansicht (bzw. passt auf Viewport an).

---

## 3. Dragging, Corner Resize & Viewport Fitting

1. **Smooth Dragging:**
   - Topbar (`42px`) + Sidebar-Header sind grabbable.
   - Clamping gegen den Viewport, damit Traffic Lights niemals außerhalb des Bildschirms verschwinden (mindestens `40px` sichtbarer Rand).
2. **Corner Resize Handle (`BottomRight`):**
   - Dezentes `14x14` Grab-Gebiet rechts unten.
   - `MinSize = (460, 340)`, `MaxSize = ViewportSize * 0.94`.
3. **Auto-Fit & Mobile Support:**
   - Überwacht `workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize")`.
   - Schaltet auf schmalen Geräten (`TouchEnabled` / Viewport `< 620px`) Sidebar automatisch kompakter und blendet eine verschiebbare **Apple Glass Floating Pill** zum Öffnen/Minimieren ein (da Mobile keine `MinimizeKey` wie `RightControl` / `G` hat).

---

## 4. Minimize Keybind & Search Trigger

- Standard-Keybind konfigurierbar (`Enum.KeyCode.RightControl` oder benutzerdefiniert).
- Keybind ignoriert Eingaben, solange `UserInputService:GetFocusedTextBox() ~= nil` ist!
- Optionaler `Ctrl+K` / Search-Icon Shortcut im Top-Header springt direkt in die globale Element-Suche.
