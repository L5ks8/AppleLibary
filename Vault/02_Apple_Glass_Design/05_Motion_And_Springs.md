---
title: Motion & Physics Spring Solver
tags: [motion, spring, animation, ux]
---

# 05 — Motion-System & Spring-Solver (`src/Motion/`)

Zurück zu [[00_Home]] | Vorherig: [[04_Typography_And_Spacing]] | Weiter zu [[01_Window_And_Chrome]]

Apple-Interfaces fühlen sich lebendig an, weil Elemente nicht starr linear animieren, sondern **physikalische Federn (Springs)** mit Unterbrechbarkeit nutzen: Wenn man während einer Animation erneut klickt, behält die Feder ihre aktuelle Geschwindigkeit bei und springt niemals!

---

## 1. Custom Spring-Solver (`src/Motion/Spring.lua`)

Jede animierbare Zahl (oder `Vector2` / `UDim2` / `Color3`) wird als Feder-Zustand modelliert:

$$\frac{d^2 x}{dt^2} = -k (x - x_{\text{target}}) - c \frac{dx}{dt}$$

- **Parameter:**
  - `stiffness` ($k$): Rückstellkraft (typisch `220` bis `420`)
  - `damping` ($c$): Dämpfung (kritisch gedämpft bei $c = 2\sqrt{k}$, leicht federnd bei $0.75 \cdot 2\sqrt{k}$)
- **Zentraler `RenderStepped`-Scheduler:**
  - Es läuft **genau EINE** globale `RunService.RenderStepped`-Verbindung für alle aktiven Springs!
  - Sobald $|x - x_{\text{target}}| < \epsilon$ und $|v| < \epsilon$, snapt der Spring exakt auf `target` und **deregiert sich selbst aus der Update-Liste** → **0 % CPU-Last im Ruhezustand!**

---

## 2. Standard Motion-Presets

| Preset-Name | Typ | Parameter | Einsatzort |
| :--- | :--- | :--- | :--- |
| `Snappy` | Spring | `stiffness = 380, damping = 28` | Toggle-Thumb, Button-Press-Scale (`0.985`), Checkbox |
| `Gentle` | Spring | `stiffness = 220, damping = 24` | Sidebar Active-Pill Gleiten, Window Open/Minimize |
| `BouncyToast` | Spring | `stiffness = 280, damping = 18` | Notification-Einblendung mit leichtem Überschwinger |
| `HoverQuick` | Tween | `0.14s, Enum.EasingStyle.Quint, Out` | BackgroundColor / Transparency auf Hover |
| `DropdownPop` | Spring | `stiffness = 340, damping = 26` | Dropdown-Menü aufklappen + `UIScale` (`0.94 → 1.0`) |
| `Accordion` | Tween/Spring | `0.20s, Quint, Out` | Section ein-/ausklappen (`AutomaticSize` / Height) |
| `WindowMinimize` | Tween | `0.30s, Quart, In` | Fenster schrumpft + fadet in die Restore-Pill (Eintrag #6) |
| `WindowRestore` | Tween | `0.42s, Quint, Out` | Fenster wächst aus der Pill zurück (Eintrag #6) |
| `PillPop` | Tween | `0.26s, Back, Out` | Restore-Pill `UIScale 0.6 → 1` (Eintrag #6) |

> **Hinweis (Stand Eintrag #6):** `src/Motion/Spring.lua` ist aktuell ein zentraler TweenService-Wrapper (ein aktiver Tween pro Instanz, neuer Tween ersetzt alten). Alle neuen Animationen laufen ausschließlich über `Spring.Tween(instance, props, "<Preset>")`, nie über eigene `TweenService:Create`-Aufrufe.

---

## 3. Signature Apple Animations

1. **Sliding Glass Pill in der Sidebar:**
   - Statt dass beim Tab-Wechsel nur ein Hintergrund an/aus springt, besitzt die Sidebar ein separates `ActiveTabPill`-Frame, das per `Gentle`-Spring vertikal auf die `AbsolutePosition.Y` des gewählten Tabs gleitet.
2. **Toggle Thumb Stretch (iOS-Detail):**
   - Beim Umschalten des Toggles fährt der weiße Thumb per `Snappy`-Spring von links nach rechts und dehnt sich während der maximalen Geschwindigkeit um `+2px` in die Breite (subtil, aber extrem hochwertig!).
3. **Slider Value Pill:**
   - Beim Ziehen des Sliders fadet über dem Thumb eine kleine frosted-glass Pill ein (oder der Wert rechts skaliert sanft auf `1.06x` und färbt sich in `Accent`).
4. **Reduced Motion Option:**
   - Ein Setting `ReduceMotion = true` setzt Springs auf sofortiges Einrasten (`snap = true`), falls Nutzer maximale Schnelligkeit bevorzugen.
