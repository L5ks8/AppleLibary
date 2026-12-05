---
title: Overlays, Notifications, Modals & Tooltips
tags: [components, notifications, modal, tooltip, context-menu]
---

# 04 — Overlays, Notifications & Feedback-Systeme

Zurück zu [[00_Home]] | Vorherig: [[03_Interactive_Elements]] | Weiter zu [[01_Public_API_Design]]

Alle schwebenden Ebenen leben in einem eigenen `OverlayScreenGui` (bzw. obersten `ZIndex`-Layer im Library-`ScreenGui`), damit sie **niemals** von `ScrollingFrame`-Grenzen abgeschnitten werden.

---

## 1. macOS Glass Notifications (`Library:Notify`)

> **Stand Eintrag #8 (implementiert, ersetzt die alte Spec):** siehe Tabelle; Code `src/Components/Notification.lua`.

| Aspekt | Wert |
|---|---|
| Position | **Oben rechts**, `16 px` vom Rand, Top = `max(GuiInset, TopbarInset, 58) + 8` (unter der Roblox-Topbar) |
| Stack | Neueste **oben**, ältere rutschen nach unten (`LayoutOrder = -n`), max. `Notification.MaxVisible = 5` (ältester wird ausgeblendet) |
| Card | `340 px` breit, Höhe dynamisch (`TextService`), `Popover`-Glass, Radius `14`, Padding `16/12/14`, Title Bold 13 `TextPrimary`, Content 12 `TextSecondary` (max. ~4 Zeilen) |
| Akzentlinie | **entfernt** (kein Farbstreifen links mehr) |
| Ablauf-Anzeige | `ProgressStyle = "Bar"` (Default): `2 px` Kapsel bündig an der Unterkante (`16 px` Inset, `6 px` über Rand), Track `Hairline`/`RowDividerTrans`, Fill `TextSecondary` @ `0.35`, schrumpft linear nach links · `"None"`: keine Anzeige |
| Umschalten | global `Notification.ProgressStyle = "None"` oder pro Aufruf `Library:Notify({ ..., ProgressStyle = "None" })` |
| Rein | Wrapper (`CanvasGroup`) wächst `0 → h` (`0.36s Quint Out`, Gap steckt im Wrapper → Reflow animiert), `GroupTransparency 1 → 0` (`0.26s Quad Out`), Card federt von `+48 px` rein (`Bouncy`) |
| Raus | Card `→ +48 px` + Fade (`0.24s Quart In`), danach Wrapper kollabiert (`0.30s Quint Out`) → andere gleiten nach, dann `Destroy` |
| Interaktion | Klick auf den Toast = sofort schließen |
| Cleanup | Stack hängt im eigenen Trove (`Notification.Init`), kein globales Sweeping |

- **Offen:** Pause bei Hover, optionale Status-Icons (`Info/Success/Warning/Error`, monochrom), Ring-Countdown als dritter `ProgressStyle`, Mobile-Variante (oben zentriert).

---

## 2. Modal Dialogs / Confirmation Sheets (`Window:Dialog`)

- Dimmt das Hauptfenster leicht mit einem halbtransparenten Backdrop (`Transparency = 0.45` mit animiertem Fade-In).
- Zentrierte Glass-Card (`340 px` Breite) mit Titel, Beschreibungstext und bis zu 3 Buttons (`Primary`, `Secondary`, `Destructive`).
- Schließt automatisch bei Klick auf Action-Button oder `Esc`.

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
