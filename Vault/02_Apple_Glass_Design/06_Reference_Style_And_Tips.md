---
tags:
  - design
  - glass
  - reference
  - tips
status: implemented
---

# 06 — Reference Style & Practical UI Tips

> Dokumentation der visuellen Erkenntnisse aus dem umgesetzten macOS-/visionOS-Glassy-Design sowie bewährte Praxis-Tipps für Roblox Luau UI-Komponenten.

---

## 1. Visuelle Referenz-Analyse (Two-Column Glass Chrome)

Das umgesetzte Referenz-Layout kombiniert zwei klar getrennte Ebenen innerhalb eines abgerundeten Hauptfensters (`CornerRadius = 18px`):

1. **Dunklere Sidebar (`SidebarBg`, z. B. `rgb(15, 17, 23)`):**
   - Sitzt links als fester Navigations- und Statusbereich (`215px` Breite).
   - Enthält macOS Traffic-Lights (`Close`, `Minimize`, `Info`) ganz oben, gefolgt vom runden `AvatarHeadShot`-Profilblock (`rbxthumb://type=AvatarHeadShot&id=<UserId>&w=150&h=150`) mit `DisplayName` + gedimmtem `@Username`.
   - Abschließend eine markante **White Pill CTA** (`rgb(244, 246, 250)` mit dunklem Text) und daneben ein kompakter Minimize-Button (`—`).
2. **Hellerer Content-Slate (`WindowBg`, z. B. `rgb(24, 27, 34)`):**
   - Getrennt durch eine präzise `1px` vertikale Hairline (`Hairline`, `rgb(48, 54, 70)`).
   - Zeigt oben Kicker, großen Tab-Titel (`21px Bold`) und akzentuierten Untertitel, gefolgt von scrollbaren `Section`-Glass-Cards (`rgb(32, 36, 46)`).
3. **Specular 1px Rim Lighting (`UIGradient` auf `UIStroke`):**
   - Ein vertikaler Transparenzverlauf (`0.10 -> 0.65 -> 0.85`) lässt den oberen Rand der Glass-Cards subtil Licht einfangen — genau wie gefrostetes Glas unter Deckenlicht.

---

## 2. Praxis-Tipps für Bedienelemente

### Chunky Capsule Sliders statt dünner Linien
- Dünne `4px`-Slider-Striche wirken in Glass-Interfaces verloren und sind auf Touch-/Trackpad-Screens schwer greifbar.
- **Lösung in `Elements/Slider.lua`:** Ein **`36px–40px` hoher abgerundeter Glass-Container** (`CornerRadius = 12`) nach Vorbild des Apple Control Centers:
  - Volle Höhe dient als flüssige Akzent-Füllung (`CapsuleFill`) mit leichtem vertikalem Sheen-Gradienten.
  - Titel steht links im Balken, der gerundete Wert rechts im Balken (`ZIndex` über dem Fill).
  - Wichtig: Beim Dragging **`Window.WindowDragLocked = true`** setzen, damit das Ziehen am Slider niemals das gesamte Fenster verschiebt!

### Dropdowns & Overlays ohne Clipping
- **Problem:** `ScrollingFrame`s mit `ClipsDescendants = true` schneiden klassische Dropdown-Listen am unteren Rand ab.
- **Lösung in `Elements/Dropdown.lua`:** Popovers werden über `Window.OverlayLayer` (`ZIndex = 550`) gerendert, mit transparentem `DropdownBlocker` (`ZIndex = 540`) für Click-Outside-Close und automatischem Flip nach oben, falls unten zu wenig Platz im Viewport ist.
- **Varianten-Matrix:**
  - `Small Dropdown` (`36px` Row, `136px` Max-Popover) — mit oder ohne Searchbar (`Searchable = true/false`).
  - `Big Dropdown` (`44px–54px` Row + Description, `210px` Max-Popover) — mit oder ohne Searchbar.
  - `Multi-Select Dropdown` (`Multi = true`) — bleibt beim Klicken offen, zeigt Häkchen + Live-Zusammenfassung (`Item1, Item2` bzw. `Item1 (+N)`), optional mit Searchbar.

### Saubere Isolation & Blur-Schutz
- Niemals globale fremde Runtime-Tables überschreiben; `Core/Runtime.lua` nutzt ausschließlich `AppleGlassUI_Runtime`.
- Den `Lighting.AppleGlassUI_BackdropBlur` immer beim Minimieren (`Window:Minimize()`) deaktivieren und bei `Window:Destroy()` / `Unload()` komplett entfernen, damit kein permanenter Screen-Blur zurückbleibt.

---

Zurück zur [[00_Home|Vault-Startseite]] · Weiter zu [[02_Changelog_And_Notes|Changelog]]
