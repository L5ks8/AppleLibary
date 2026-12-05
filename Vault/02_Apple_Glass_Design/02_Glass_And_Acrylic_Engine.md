---
title: Glass & Acrylic Engine Blueprint
tags: [glass, acrylic, blur, shader-look, roblox, performance]
---

# 02 — Glass & Acrylic Engine (`src/Glass/`)

Zurück zu [[00_Home]] | Vorherig: [[01_Design_Philosophy]] | Weiter zu [[03_Color_And_Themes]]

Da Roblox kein natives CSS `backdrop-filter: blur(20px)` besitzt, kombiniert unsere Engine in `src/Glass/` das bewährte **`7kayoh/Acrylic` Camera-Glass-Verfahren** mit einer mehrschichtigen **2D-Frosting-Pipeline** und einem automatischen **Quality-Fallback**.

---

## 1. Der 5-Lagen Apple Glass Stack (von hinten nach vorn)

```mermaid
flowchart LR
    L1["1. Soft Drop Shadow<br/>(9-Slice PNG, ~0.45 Transp.)"] --> L2["2. 3D Acrylic Mesh/DOF<br/>(Camera-projiziert, optional)"]
    L2 --> L3["3. Tint Layer<br/>(BaseColor + UIGradient)"]
    L3 --> L4["4. Micro Noise Grain<br/>(Tileable Noise PNG, ~0.95 Transp.)"]
    L4 --> L5["5. Inner Specular UIStroke<br/>(1px Border + Light-to-Dark UIGradient)"]
```

### Schicht-Details in Roblox
1. **Outer Soft Shadow (`ImageLabel`):**
   - `SliceCenter = Rect.new(49, 49, 450, 450)`, `ScaleType = Slice`, `ZIndex = 0`, rundum `+18px` bis `+28px` Überstand, weiche Schattenfarbe (`#000000`, `ImageTransparency = 0.55`). Verleiht das „schwebende Fenster“-Gefühl wie auf macOS.
2. **3D Camera Acrylic Blur (`AcrylicPart` + `DepthOfFieldEffect`, `High` Mode):**
   - Ein kleines `Glass`-Material `Part` (`Material = Enum.Material.Glass`, `Transparency = 0.98`, `CanCollide = false`, `CanQuery = false`, `CanTouch = false`, `CastShadow = false`) wird jeden `RenderStepped` exakt auf die Screen-Koordinaten des Fensters in `~0.5–1.0` Studs Abstand vor `workspace.CurrentCamera` projiziert.
   - Ein subtiler `DepthOfFieldEffect` in `Lighting` (mit sanfter `InFocusRadius` + `NearIntensity`) weicht alles hinter dem Glass-Mesh leicht auf — **WICHTIG:** vorherige Werte von `Lighting` werden gespeichert und beim Minimieren/Schließen restlos wiederhergestellt!
   - **Auto-Disable Check:** Wenn in Roblox `GraphicsQualityLevel < 8` ist (Glass-Shader rendert in Roblox auf niedrigen Stufen nicht brechend), schaltet die Engine automatisch auf **Medium** (2D Frost) herunter.
3. **2D Translucent Tint Layer (`Frame` + `UIGradient`):**
   - `BackgroundTransparency = 0.16..0.34` (Dark Glass) bzw. `0.12..0.24` (Light Glass).
   - Ein diagonaler oder vertikaler `UIGradient` sorgt dafür, dass oben links minimal mehr Licht liegt als unten rechts (`ColorSequence` mit `3–5%` Helligkeitsunterschied).
4. **Micro-Noise Grain Overlay (`ImageLabel`):**
   - `ScaleType = Enum.ScaleType.Tile`, `TileSize = UDim2.fromOffset(128, 128)`, `ImageTransparency = 0.94..0.96`.
   - Verhindert flache „Plastik“-Optik und simuliert echte geätzte Milchglas-Streuung.
5. **Specular Edge (`UIStroke` + `UIGradient`):**
   - `Thickness = 1`, `ApplyStrokeMode = Enum.ApplyStrokeMode.Border`.
   - Vertikale `Transparency`-Sequence (`0.72 → 0.88 → 0.95`), sodass die obere Kante wie echtes gebrochenes Glas glänzt.

---

## 2. Quality-Modi (`GlassQuality`)

| Modus | 3D Camera Glass + DOF | Noise Grain | Specular Gradient | Tint Alpha | Performance |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `"High"` | Aktiv (falls GFX >= 8) | Ja | Ja | Translucent (`~0.24`) | Hochwertigster Apple-Look |
| `"Medium"` | Aus | Ja | Ja | Etwas dichter (`~0.16`) | Optimal für Dauerbetrieb / Farming |
| `"Low"` | Aus | Aus | Einfarbig | Standard (`~0.10`) | Minimaler GPU/Drawcall-Bedarf |
| `"Off"` | Aus | Aus | Aus | Solid (`0.02`) | Maximale Lesbarkeit / Potato PC |

---

## 3. Wichtige Implementierungs-Fallstricke (Lessons Learned)

1. **`ClipsDescendants` vs. `UIStroke` / Shadow:** Ein äußerer Shadow darf **nicht** in einem Frame mit `ClipsDescendants = true` stecken, sonst wird der Schatten abgeschnitten. Shadow liegt daher als Geschwister-`ImageLabel` direkt im Root-Container hinter dem geclippten Glass-Frame.
2. **ScrollingFrames hinter/auf Glass:** Scroll-Inhalte liegen in einem sauberen Sub-Frame mit `ClipsDescendants = true`; nur Popups (Dropdowns, Tooltips, Colorpicker) werden in eine eigene oberste **Overlay-Schicht** (`OverlayLayer`) gerendert, damit sie niemals abgeschnitten werden!
3. **Respekt vor Spiel-Lighting:** Blox Fruits verändert z. B. bei Leviathan / Frozen Dimension / Nacht eigenes `Lighting` (`LightingLayers`, `Atmosphere`, `Blur`). Unser 3D-Acrylic darf bestehende Spiel-Effekte niemals zerstören oder überschreiben, sondern legt sein eigenes tagged Objekt `AppleGlass_DOF` (optional, abschaltbar) nur bei geöffnetem Fenster an und räumt es beim Minimieren sofort auf.
4. **`ClipsDescendants` clippt nicht rund:** Roblox ignoriert `UICorner` beim Clipping. Ein Container, dessen Kinder bis an die Ecken reichen (Sidebar!), muss eine `CanvasGroup` mit `UICorner` sein. Strokes, die rund geclippt werden sollen, gehören auf einen inneren Inset-Frame. (Eintrag #6)
5. **Backdrop-Blur (aktueller Stand, Eintrag #6):** Ersetzt die alte "WorldBlur default off"-Regel. Blur ist standardmäßig an, wird nur über den eigenen Namen `AppleGlassUI_BackdropBlur` gefunden/erstellt (fremde `Blur`-Effekte des Spiels bleiben unberührt), per Tween auf Zielstärke gefahren und beim Minimieren auf `0` gefadet + `Enabled = false`. Abschaltbar über `WorldBlur = false` bzw. `Library:SetWorldBlur(false)`.
6. **Blur allein hebt das Fenster nicht ab (Eintrag #7):** Über flachen Szenen ist ein `BlurEffect` kaum sichtbar, und gestapelte transluzente Flächen (Sidebar auf Fensterfüllung) werden praktisch deckend (`t_gesamt = t1 · t2`). Regeln: (a) Fensterfüllungen nie stapeln, jede Fläche (Sidebar, `ContentBg`) trägt ihre eigene Füllung, die `MainFrame`-CanvasGroup bleibt klar; (b) hinter dem Fenster immer der `Backdrop`-Layer (Dim + Vignette, Tokens `BackdropDim`/`BackdropDimTrans`/`BackdropVignetteTrans`), der mit dem Blur ein-/ausfadet; (c) Blur-Guard + Runtime-Cleanup-Callback, damit Hot-Reloads und fremde Skripte den Effekt nicht still abschalten.
