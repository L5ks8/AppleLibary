---
title: Overlays, Notifications, Modals & Tooltips
tags: [components, notifications, modal, tooltip, context-menu]
---

# 04 — Overlays, Notifications & Feedback-Systeme

Zurück zu [[00_Home]] | Vorherig: [[03_Interactive_Elements]] | Weiter zu [[01_Public_API_Design]]

Alle schwebenden Ebenen leben in einem eigenen `OverlayScreenGui` (bzw. obersten `ZIndex`-Layer im Library-`ScreenGui`), damit sie **niemals** von `ScrollingFrame`-Grenzen abgeschnitten werden.

---

## 1. macOS Glass Notifications (`Library:Notify`)

- **Position:** Unten rechts (Desktop) oder oben zentriert (Mobile, kleiner Abstand zur Statusbar).
- **Layout:** `310 px` Breite, `AutomaticSize.Y`, Glass-Card mit Soft Shadow + `1 px` Specular Stroke.
- **Inhalt:**
  - Links: optionales Icon (oder Status-Farbbalken/Symbol für `"Info"`, `"Success"`, `"Warning"`, `"Error"`).
  - Mitte: fetter `Title` + max. 3 Zeilen `Content`.
  - Rechts oben: dezenter Close-Button `×`.
  - Unten: hauchdünner `2 px` Countdown-Balken (`Duration`, pausiert bei Mouse-Hover!).
- **Animation:** Spring (`BouncyToast`) rein von rechts (`X + 40 → 0`), Stack-Verschiebung geschmeidig animiert; bei `> 5` gleichzeitigen Toasts wird der älteste sauber ausgeblendet.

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
