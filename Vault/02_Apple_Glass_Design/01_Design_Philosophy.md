---
title: Apple Liquid Glass Design Philosophy
tags: [design, apple, hig, liquid-glass, visionos, macos]
---

# 01 — Apple Liquid Glass & macOS Design-Philosophie

Zurück zu [[00_Home]] | Vorherig: [[04_Build_And_Bundler]] | Weiter zu [[02_Glass_And_Acrylic_Engine]]

Was unterscheidet echtes **Apple Glass Design** (macOS Sequoia + visionOS Liquid Glass) von billigem „transparenten Kasten mit Neon-Rand“? Es basiert auf **4 strengen Prinzipien**:

---

## 1. Tiefen-Hierarchie statt Transparenz-Chaos

Bei Apple gibt es **klare Material-Stufen**, niemals überall denselben Alpha-Wert:

| Material-Ebene | Verwendung | Optische Wirkung |
| :--- | :--- | :--- |
| **Layer 0 — Window Backdrop** | Äußeres Fenster + Sidebar | Stark gefrostet (`0.18–0.32` Basis-Transparenz je nach Theme), subtiler 3D-Blur dahinter |
| **Layer 1 — Content Canvas** | Scrollbare Tab-Fläche rechts | Etwas ruhiger & kontrastreicher (`0.10–0.18` BackgroundTransparency über Layer 0), damit Text mühelos lesbar bleibt |
| **Layer 2 — Elevated Glass Cards** | `Section`-Container & Modals | Leicht hellere Tönung + **1px Specular Highlight Stroke** oben heller als unten |
| **Layer 3 — Interactive Controls** | Buttons, Toggle-Pills, Slider-Thumbs | Kompakt, klar abgegrenzt, reagieren sofort mit Helligkeits-Shift & Micro-Scale |

---

## 2. Specular Rim Light (Lichtkante statt Neon-Outline)

Echtes Glas fängt oben Licht und fällt nach unten leicht ab. Darum gilt bei uns:
- **NIEMALS** grelle einfarbige Ränder (`Color3.fromRGB(0, 170, 255)` um die ganze Box).
- **IMMER** ein 1px `UIStroke` (`ApplyStrokeMode = Border`) mit einem **vertikalen `UIGradient`**:
  - Oben (`0.0`): weiße Lichtreflexion (`Transparency = 0.72` bis `0.80`)
  - Mitte (`0.5`): stark abgeschwächt (`Transparency = 0.90`)
  - Unten (`1.0`): dunklerer/neutraler Abschluss (`Transparency = 0.94`)

Dieses eine Detail erzeugt in Roblox sofort den echten **geschliffenen Apple-Glaskanten-Look**.

---

## 3. Zurückhaltung bei Farbe (Accent sparsam einsetzen)

- Die Hauptfläche bleibt neutral (tiefes Rauchglas im Dark Mode, Milchglas im Light Mode).
- **Nur aktive Zustände** tragen die Akzentfarbe (z. B. Apple System Blue `#0A84FF` / `#007AFF`):
  - Aktiver `Toggle`-Track
  - Gefüllter Teil des `Slider`-Tracks
  - Primary CTA `Button`
  - Aktiver Fokus-Ring beim Tippen im `Input`
  - Subtiler Indicator am aktiven Tab

---

## 4. Taktile Lebendigkeit

Jede Interaktion fühlt sich physisch an:
- **Hover:** Sanftes Aufhellen (`+4–6%` Luminanz) + weicher Specular Sheen.
- **Press (`MouseButton1Down`):** Minimales Eindrücken (`Scale 0.985`) per Spring.
- **Release:** Schnelles, organisches Zurückfedern ohne robotische Linear-Tweens.
- **Dismiss / Resize:** Flüssige Größe ohne flackernde Child-Clip-Artefakte.
