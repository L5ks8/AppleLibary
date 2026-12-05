---
title: Changelog, Decisions & Expanding Ideas Log
tags: [roadmap, changelog, notes, vault-log]
---

# 02 — Changelog & Ideen-Log (*„Der Rest kommt nach und nach“*)

Zurück zu [[00_Home]] | Vorherig: [[01_Build_Phases]]

Dieser Bereich dient als lebendiges Logbuch für alle künftigen Design-Ideen, Referenzen, Asset-IDs, Tweaks und Entscheidungen rund um unsere **Apple Glassy UI Library**.

---

## Eintrag #1 — 2026-12-05: Projektstart, GitHub-Benchmark & Vault-Aufbau

- **GitHub-Recherche durchgeführt:**
  - `dawid-scripts/Fluent`: Trennung in `src/Acrylic`, `src/Components`, `src/Elements`, `src/Themes`, `Addons/`, `Assets/`, `build/`.
  - `Footagesus/WindUI`: `src/components`, `src/elements`, `src/themes`, `src/Icons/` Submodul + `default.project.json`.
  - `deividcomsono/Obsidian`, `SiriusSoftwareLtd/Rayfield`, `biggaboy212/Maclib`: Root-/Single-File-Distribution für `loadstring` + `SaveManager`/`ThemeManager`.
- **Ordner-Layout unter `Ui Libary/` erstellt:**
  - `src/` (`Core`, `Glass`, `Motion`, `Components`, `Elements`, `Themes`, `Icons`, `Addons`, `Utils`)
  - `Assets/` (`Textures`, `Icons`, `Fonts`)
  - `Build/` (`Bundler`, `Scripts`)
  - `Dist/`, `Examples/`, `Tests/`, `Vault/` (`01_Architecture` → `05_Roadmap`)
- **Apple Glassy UI Vault angelegt (19 Dokumente):**
  - Komplette Spezifikation für Glass-Engine, Specular `UIStroke`, 5 Themes, konzentrische Radien, Spring-Solver, macOS Window-Chrome, alle 14 Elemente, Overlays, Addons und Phase 0–7 Roadmap.

### Eintrag #2 — Erste vollständige Apple Glassy UI Library Implementierung & Showcase
- **Implementierte Module (`src/`):**
  - Core & Foundation: `Utils/Color.lua`, `Utils/Instance.lua`, `Core/Signal.lua`, `Core/Trove.lua`, `Core/Runtime.lua`, `Motion/Spring.lua`, `Core/Init.lua`
  - Glass & Layout: `Themes/Themes.lua` (4 Themes: `AppleGlassDark`, `ObsidianGlass`, `AppleGlassLight`, `VisionOSFrost`), `Glass/GlassSurface.lua`, `Components/Notification.lua`, `Components/Section.lua`, `Components/Tab.lua`, `Components/Window.lua`
  - Elemente: `Button.lua`, `Toggle.lua`, `Checkbox.lua`, `Slider.lua` (`36px–40px` Control-Center Capsule Bars), `Dropdown.lua` (`Small`, `Big`, jeweils mit/ohne `Searchbar`, sowie `Multi-Select`), `Paragraph.lua`
- **Build & Showcase:**
  - `Build/Bundler/bundle.py` erzeugt `Dist/AppleGlassUI.lua` und `Dist/Showcase_Runnable.lua` (über `Examples/Showcase.lua`).
  - Vault erweitert um [[06_Reference_Style_And_Tips]].

### Eintrag #3 — Apple iOS 26 Liquid Glass Overhaul & Zero-Overlap Architektur (v2.0.0)
- **Overlap- & Bugfixes:**
  - `AutomaticSize = None` + deterministische `AbsoluteContentSize` Sync in `Section.lua`, `Tab.lua` & `TextService:GetTextSize` in `Paragraph.lua`.
  - `OverlayLayer.AbsolutePosition`-relative Popover-Berechnung (100% immun gegen `IgnoreGuiInset`-Versatz) + Single-Popover Registry in `Window.lua`.
  - Pure-Geometry Vektor-Icons in `src/Utils/Icons.lua` statt Unicode-Glyphs (`□`-Fix), fester `textCut` gegen Label-/Pill-Kollisionen.
  - Floating Inset macOS 26 Sidebar mit Live-Tab-Suchleiste, iOS 26 Elongated Toggle (`52x28px`), Value-Badge auf `38-42px` Slidern, mehrschichtige Drop Shadows & `WorldBlur = false` Default.
- **Verifikation:** Bounding-Box Audit über alle 4 Tabs (`Overlaps = 0`), Live-Screenshots via `roblox-mcp` (`Controls`, `Sliders`, geöffnetes `BigWithSearch`-Popover) & Vault-Update [[07_iOS26_Liquid_Glass_Overhaul]].

### Eintrag #4 — Pure Monochrome MacBook Design (`MacBookDark`, `MacBookBlack`, `MacBookGrey`, `MacBookWhite`)
- **Design-Umstellung:**
  - Alle 4 Themes auf reine Graustufen/Schwarz/Weiß-Tokens ohne blaue, grüne, lila oder rote UI-Elemente umgestellt (`src/Themes/Themes.lua`).
  - `Tab.lua` auf macOS-Finder-Pill umgestellt, `Section.lua` ohne farbige Dots, `Slider.lua` / `Toggle.lua` / `Checkbox.lua` / `Button.lua` / `Dropdown.lua` / `Notification.lua` rein monochrom mit erhöhter Glas-Transparenz.
- **Hotfix bei Live-Theme-Switch:** `{ __mode = "k" }` in `Themes.lua` durch starke `bindings`-Table + `Themes.ClearBindings()` ersetzt, nachdem ein `MacBookWhite`-Screenshot zeigte, dass Luau GC einzelne Wrapper-Keys entfernt hatte. Erneut in `MacBookDark` & `MacBookWhite` per Screenshot verifiziert.
- **Vault:** Neu angelegt [[08_MacBook_Monochrome_Design]].

### Eintrag #5 — 1:1 macOS System Settings Nachbildung (Zero-Clutter GroupedFormStyle)
- **Kompletter 1:1 Umbau nach Apple HIG / macOS Sonoma & Sequoia Specs:**
  - `Window.lua` (`740×500`, `Radius = 12`): Bündige `215px` Sidebar ohne Footer-Clutter + echte `< >` History-Buttons in der `52px` Titlebar (`15px Bold` Titel).
  - `Section.lua`: Echtes macOS `GroupedFormStyle` — Titel außerhalb über der `10px`-Card, flache Zeilen ohne Doppel-Rahmen und `12px`-eingerückte `1px`-Trennlinien.
  - `Button.lua` (`24px` Push Button), `Toggle.lua` (`38×22px` Switch), `Checkbox.lua` (`16×16px`), `Slider.lua` (`26px` Control Center Capsule mit Rund-Knob), `Dropdown.lua` (`NSPopUpButton` Double-Chevron-Badge + `NSMenu`-Popover mit linker Checkmark-Spalte), `Utils/Icons.lua` (`DoubleChevron`, `ChevronLeft`).
- **Live-Verifikation (`L5ks8`):** `Overlaps = 0`, 4 echte OS-Screenshots geprüft (*General*, *Control Center*, geöffnetes *NSMenu*-Popover, *MacBookWhite* Light Mode) & [[09_macOS_System_Settings_1to1]].

## Eintrag #6 — 2026-12-05: Runde Ecken, Minimize-Animation, cleane Sidebar & Hintergrund-Blur
- **Idee / Entscheidung:** Live-Feedback auf `L5ks8`: Fenster hatte eckige Kanten, Minimize hatte keine Animation, Sidebar-Links wirkten unruhig, Hintergrund-Effekt fehlte.
  - **Ecken:** Ursache war `ClipsDescendants` (ignoriert `UICorner`) → `MainFrame` ist jetzt `CanvasGroup` + `UICorner 12`, Rim-Stroke auf innerem Inset-Frame, `WindowRoot` mit `UICorner` für runden Schatten.
  - **Minimize/Restore:** Scale + Fade + Flug in die Restore-Pill und zurück, Pill-Pop, unterbrechbar (`_animToken`), neue API `Window:Toggle()`.
  - **Sidebar:** einheitliches Font-Gewicht, animierte Pill/Textfarbe, dezenter Hover über neues Token `SidebarHoverTrans`.
  - **Hintergrund-Blur:** wieder an (Default), weich ein-/ausgeblendet, beim Minimieren aus, Quality-abhängige Stärke, Hot-Reload-sicher.
- **Betroffene Module:** `src/Components/Window.lua`, `src/Components/Tab.lua`, `src/Glass/GlassSurface.lua`, `src/Motion/Spring.lua`, `src/Themes/Themes.lua`, `src/Core/Init.lua`, `Examples/Showcase.lua` · Doku: [[09_macOS_System_Settings_1to1]] (Abschnitt 3), [[02_Glass_And_Acrylic_Engine]] (Fallstricke 4–5), [[05_Motion_And_Springs]] (neue Presets).
- **Asset-IDs / Werte / Screenshots:** Radius `12`/Rim `11`, Minimize-Scale `0.22`, `WindowMinimize 0.30s Quart In`, `WindowRestore 0.42s Quint Out`, `PillPop 0.26s Back Out`, Blur High `14` / Medium `8`, `SidebarHoverTrans` `0.86/0.84/0.80/0.82`. Live auf `L5ks8` verifiziert: 0 Konsolen-Fehler, Screenshots offen/minimiert/wiederhergestellt, Blur `14 → 0 → 14`.
- **Nächster Schritt:** Optional Sidebar-Icons (monochrome Icon-Tiles) über `src/Icons/`, Close-Animation analog zu Minimize, Mobile-Pill aus Restore-Pill ableiten.

## Eintrag #7 — 2026-12-05: Sichtbarer Hintergrund-Effekt (Blur + Dim + Vignette + Glas-Fenster)
- **Idee / Entscheidung:** Live-Feedback auf `L5ks8`: "Hintergrund-Heraushebe-Effekt" nicht sichtbar. Ursachen: (1) Sidebar (`0.14`) lag auf der Fensterfläche (`0.08`) → kombiniert ~99 % deckend, Blur schien nirgends durch; (2) Ein reiner Lighting-`BlurEffect` ist über flachen Szenen (Ozean/Himmel) kaum zu erkennen; (3) Blur war live `Enabled=false` (Toggle/Hot-Reload: alte Session-Module behielten State, kein Cleanup-Callback).
  - **Backdrop-Layer:** neue `CanvasGroup "Backdrop"` im eigenen ScreenGui unter `WindowRoot` (ZIndex 1): Vollflächiges Dim + Vignette aus zwei gekreuzten linearen `UIGradient`s (Ränder dunkel, Mitte klar). Fadet per `GroupTransparency` zusammen mit dem Blur (Open/Restore `Gentle` ein, Minimize `WindowMinimize` aus). Sichtbar solange Fenster offen und Quality ≠ `Off`, auch wenn der Blur-Toggle aus ist.
  - **Glas-Fenster:** `MainFrame` (CanvasGroup) selbst jetzt transparent; neue `ContentBg` rechts der Sidebar trägt `WindowBg`. Sidebar und Content haben je eine eigene, nicht gestapelte Füllung → Blur scheint sichtbar durch.
  - **Blur robust:** Ein Guard (`GetPropertyChangedSignal("Enabled")`, nur auf unserem eigenen Effekt) schaltet den Blur wieder an, falls etwas ihn bei offenem Fenster abschaltet. `CreateWindow` räumt alten Blur auf und registriert `DestroyBackdropBlur` als Runtime-Cleanup-Callback.
- **Betroffene Module:** `src/Glass/GlassSurface.lua` (`CreateBackdrop`, Guard), `src/Components/Window.lua` (Backdrop, `ContentBg`), `src/Themes/Themes.lua` (neue Tokens), `src/Core/Init.lua` (Hot-Reload) · Doku: [[02_Glass_And_Acrylic_Engine]] (Fallstrick 6).
- **Asset-IDs / Werte / Screenshots:** Neue Tokens `BackdropDim` (Dark/Black `0,0,0`, Grey/White `18,18,22`), `BackdropDimTrans` `0.62/0.56/0.74/0.78`, `BackdropVignetteTrans` `0.55/0.50/0.66/0.70` (Dark/Black/Grey/White). `WindowTransparency` `0.16/0.12/0.16/0.12`, `SidebarTransparency` `0.28/0.24/0.28/0.24`. Vignette-Gradient `0→0, 0.32→1, 0.68→1, 1→0`. Debug-Attribut `Backdrop:GetAttribute("Shown")`. Live auf `L5ks8` verifiziert: offen Blur `14` + Backdrop `0`, minimiert Blur aus + Backdrop `1`, wiederhergestellt wieder `14/0`, keine Konsolen-Fehler.
- **Nächster Schritt:** Optional Backdrop-Stärke als Slider im Showcase ("Background Dim"), Spiel-HUD bleibt bewusst unverblurrt (Roblox blurrt keine GUIs).

## Eintrag #8 — 2026-12-05: Notifications oben rechts, ohne Akzentlinie, neue Ablauf-Leiste
- **Idee / Entscheidung:** Toasts saßen unten rechts mit farbiger Linie links und einer 3px-Bar. Jetzt macOS-artig: oben rechts unter der Roblox-Topbar, neueste oben, weicher Spring-Slide + Fade rein/raus, animierter Reflow. Akzentlinie entfernt. Ablauf-Anzeige neu als `2px` monochrome Kapsel bündig an der Unterkante (`ProgressStyle = "Bar"`), abschaltbar mit `"None"` (global oder pro `Notify`). Klick schließt den Toast.
- **Betroffene Module:** nur `src/Components/Notification.lua` (Motion-Werte lokal, `Spring.lua` unverändert) · Doku: [[04_Overlays_And_Feedback]] (Abschnitt 1).
- **Asset-IDs / Werte / Screenshots:** Breite `340`, Rand `16`, Gap `10`, Radius `14`, Slide `48px`, Grow `0.36s Quint Out`, FadeIn `0.26s Quad Out`, SlideOut `0.24s Quart In`, Collapse `0.30s Quint Out`, Bar Fill `TextSecondary @0.35` auf `Hairline/RowDividerTrans`. Live auf `L5ks8`: 3 Toasts gestapelt (1-/2-zeilig, ohne Leiste) korrekt oben rechts, Flood-Test 7× → max. 5 sichtbar, nach Ablauf `0` Reste, keine Konsolen-Fehler.
- **Nächster Schritt:** Hover-Pause, monochrome Status-Icons, optional Ring-Countdown als dritter `ProgressStyle`.

## Eintrag #9 — 2026-12-05: Native UIShadow, macOS Notification Banners & Appearance Accent Color Switcher
- **Idee / Entscheidung:** Abschluss der Design-Verfeinerung nach direktem Nutzer-Feedback:
  - **Native `UIShadow` Engine (`GlassSurface.AddShadow`):** Ersetzt gestapelte Frame-Halos durch echtes Roblox `Instance.new("UIShadow")` (+ 9-Slice `rbxassetid://6015897843` Fallback) an `WindowRoot`, `DropdownPopover` und `ToastCard`.
  - **1:1 macOS Notification Banners (`Notification.lua`):** Oben rechts, Standard-`Frame`-Wrapper (verhindert GPU-Render-Ausfall bei initial `0px`-`CanvasGroup`), `16px` Radius, `36×36px` Squircle-Icon mit rein-geometrischem `Icons.Bell`, `"now"`-Zeitstempel → Hover `×`-Close-Button inkl. Countdown-Pause.
  - **Accent Color Switcher (`Themes.lua`, `AccentPicker.lua`, `Init.lua`, `Section.lua`):** 6 macOS System-Akzentfarben (`Graphite`, `Blue`, `Green`, `Purple`, `Orange`, `Red`) im *Appearance*-Tab zum Live-Umschalten von Toggles, Checkboxes & aktiver Sidebar-Auswahl (`Library:SetAccent`).
- **Live-Verifikation (`L5ks8`):** `luau-lsp` `0` Fehler (`TopLocals_Lib=3`, `TopLocals_Showcase=12`), Screenshots geprüft (`MacShadow`, *Appearance* Swatches, `Green`-Accent-Switch, Scale-to-Pill Minimize/Restore, Live Top-Right Notification Banner) & [[10_UIShadow_Minimize_Notifications_And_Accents]].

## Eintrag #10 — 2026-12-05: Globale Sidebar Settings-Suche, RichText-Highlight & Click-to-Navigate
- **Idee / Entscheidung:** Vollwertige globale Einstellungs-Suche in der Sidebar analog zum modernen Settings-Search-Pattern:
  - **`src/Utils/Search.lua`:** Substring- & geordnetes Fuzzy-Scoring (`48%–99%`), Escaping (`&`, `<`, `>`) und sicheres RichText-Highlighting mit `<b><font color="#..."><stroke ...>` (bewusst ohne nicht-unterstütztes `<mark>`).
  - **Auto-Indexing (`Section.lua` + alle 7 `Elements/*.lua`):** `Section:AttachRow(rowFrame, meta)` registriert jedes Control (`Title`, `Description`, `Kind`) automatisch über `Window:RegisterSearchItem`.
  - **Sidebar Search UI & Navigation (`Window.lua`):** `×`-Clear-Button + Fokus-Ring in `SidebarSearch`, dynamische `Search Results (N)`-Liste mit Bullet-Dot, Score %, Wrapping über `TextService:GetTextSize` (`Overlaps = 0`) sowie `Window:NavigateToSearchItem` (Tab-Wechsel + Quint-Out Smooth-Scroll + pulsierender `SearchRowHighlight`-Rahmen).
- **Live-Verifikation (`L5ks8`):** `luau-lsp` `0` Issues (`TopLocals_Lib=3`, `TopLocals_Showcase=12`), Live-Tests mit `"sc"` (`11` Results, `Overlaps=0`), `"blur"` (Klick auf `Background Blur` `97%` → automatischer Sprung in `Appearance` + aktiver `SearchRowHighlight` Screenshot-verifiziert) und `×`-Clear-Button (`0` Konsolen-Fehler) · Doku: [[11_Global_Settings_Search_And_Highlight]].

## Eintrag #11 — 2026-12-05: Keybind, Input, Segmented, ColorPicker & Inline Row-Accessories
- **Idee / Entscheidung:**
  - Vier neue eigenständige Controls erstellt: `src/Elements/Keybind.lua` (`Toggle`/`Hold`/`Always` Popover-Modi + Capture), `src/Elements/Input.lua` (Clear-`×`, `NumericOnly`, `MaxLength`, Focus-Ring), `src/Elements/Segmented.lua` (`Spring.Snappy` Thumb) und `src/Elements/ColorPicker.lua` (SV-Canvas, Hue/Opacity-Bars, Hex-Box auf `OverlayLayer`).
  - `Toggle`, `Button` und `Checkbox` mit `RightControls`-Leiste erweitert: akzeptieren jetzt sowohl inline-Config (`Keybind`, `Input`, `ColorPicker`) als auch nachträgliches Chaining (`:AddKeybind`, `:AddInput`, `:AddColorPicker`) in derselben Row ohne Label-Overlap.
  - Zusätzliche Akzentfarben entfernt (`Themes.lua`, `Window.lua`), sodass nur eingeschaltete Toggles macOS-Blau sind; `BackdropDim`-Tokens (`Themes.lua`, `GlassSurface.lua`) und `Themes.Bind` Property-Merge / `RestorePill` (`Window.lua`) gefixt.
- **Live-Verifikation (`L5ks8`):** `luau-lsp` `0` Fehler (`TopLocals_Lib=3`, `TopLocals_Showcase=14`), Live-Screenshots für `General` (`Quick Action [G]`, `Teleport [Input][Go]`, `Automatic Sync [F][Toggle]`, `Custom Speed [50][Toggle]`, `Overlaps=0`), `Inputs & Pickers` (offener `ColorPicker`-Popover, `NumericOnly="123.5"`, `Segmented` auf `High`) und Suche `"esp"` (`Search Results (6)`) verifiziert · Doku: [[12_Keybind_Input_Segmented_ColorPicker_And_Inline_Accessories]].

## Eintrag #12 — 2026-12-05: Neutraler Cloudflare Worker CDN (`glass-ui`) statt öffentlichem GitHub
- **Idee / Entscheidung:** Auslieferung von `Dist/AppleGlassUI.lua` über einen neutralen Cloudflare Worker (`glass-ui` unter `https://glass-ui.glassui-cdn.workers.dev/lib`), sodass das GitHub-Repo privat bleibt und weder Username noch Repo-Name nach außen sichtbar sind.
  - **Worker (`Worker/src/index.js`, `Worker/cloudflare.config.ts`):** `GET`/`HEAD /lib` liefert die komprimiert gebündelte Library (`DecompressionStream("gzip")` + Cache) mit `200 OK`; Webbrowser (`Sec-Fetch-*`, `Accept: text/html`, Browser-User-Agents ohne `Roblox`) sowie `/` und alle übrigen Pfade erhalten `404 Not Found` (`no-store`, `noindex, nofollow`).
  - **Bundler & Deploy (`Build/Bundler/bundle.py`, `Build/Scripts/deploy_worker.ps1`):** `bundle.py` erzeugt neben `Dist/AppleGlassUI.lua` und `Dist/Showcase_Runnable.lua` 4 gzip+base64-ES-Module (`Worker/src/lib_part1.js`..`lib_part4.js`, je `13,346` Bytes) inkl. SHA-256-Prüfsummen; `deploy_worker.ps1` automatisiert Bundle + `cf deploy`.
- **Live-Verifikation (`L5ks8` + HTTP):** Node-Check (`200 214526`, Browser/Root `404`), `curl.exe` gegen `https://glass-ui.glassui-cdn.workers.dev/lib` (`Roblox/WinInet` → `200 214526`; Browser-Header → `404 9`; `/` → `404 9`) und Live-Test in Roblox auf `L5ks8` (`game:HttpGet(...)` + `loadstring(...)()` → `Bytes=214526`, `Version="2.0.0"`, `HasCreateWindow=true`, `CompileErr=nil`).

## Eintrag #13 — 2026-12-05: Eigene `.lua`-Datei pro Theme (`src/Themes/MacBook*.lua`) & Obsidian-Sektion `06_Apple_Hub`
- **Idee / Entscheidung:** Jedes Theme hat jetzt seine eigene modulare Datei (`src/Themes/MacBookDark.lua`, `MacBookBlack.lua`, `MacBookGrey.lua`, `MacBookWhite.lua`); `src/Themes/Themes.lua` bindet sie nur noch über `require("Themes/...")` ein und `Build/Bundler/bundle.py` bündelt alle 4 Theme-Module direkt vor `Themes/Themes`.
- **Zusätzlich:** Neuer Obsidian-Vault-Bereich `06_Apple_Hub/` ([[00_Hub_Home]] bis [[04_Hub_Changelog_And_Notes]]) samt Verlinkung in [[00_Home]] für den eigenständigen Hub im Ordner `AppleHub/`.

## Eintrag #14 — 2026-12-05: Modal Dialogs (`Dialog.lua`), Steppers (`Stepper.lua`) & Split-Columns (`Section:AddSplit`)
- **Idee / Entscheidung:** Ergänzung zentraler macOS-Komponenten nach direktem Nutzer-Feedback:
  - **`src/Components/Dialog.lua`:** Zentriertes macOS-Confirmation-Sheet (`Window:Dialog`, `Window:CloseDialog`) mit Scrim, Icon-Badge und bis zu 3 Buttons (`Destructive`, `Accent`/`Primary`, `Secondary`).
  - **`src/Elements/Stepper.lua`:** `Section:AddStepper` mit `ValuePill` und gekapseltem `[ - | + ]`-Control inkl. konzentrischer Hover-Fills (`Radius = 5`) und Hold-to-Repeat.
  - **`Section:AddSplit` / `AddColumns` / `AddRow`:** Nebeneinander platzierbare Spalten (`2–4` Columns) mit vertikalen `1px`-Hairline-Trennern und automatischer Höhen-Synchronisation.
- **Verifikation:** Live auf `L5ks8` & `qay_1098` (0 Konsolen-Fehler, Screenshots geprüft).

## Eintrag #15 — 2026-12-05: Blaue Linear-Slider, Date/Time/Wheel-Picker & Scroll-Isolation
- **Idee / Entscheidung:** Umbau von `Slider.lua` & neues Element `Picker.lua` nach Apple HIG:
  - **`Slider.lua`:** Grüne Compact-Bar-Slider entfernt; behalten wurden `Linear` (mit/ohne `TickMarks`) und `Capsule` in Apple Blue (`ToggleOnBg`, `0, 122, 255` Light / `10, 132, 255` Dark).
  - **`Picker.lua`:** `Date` (opaker Monochrom-Kalender als `Compact`-Popover oder `Inline` mit blauem Toggle) & `Time`/`DateTime`/`Columns` (`Wheels`-Drum mit exponentiellem Inertia-Scrolling); blaue/grüne Chip-Grids & Kalender-Fremdfarben entfernt.
  - **Scroll- & Popover-Isolation:** `InstanceUtil.CreateWheelSink` (`CanvasSize = 20000`, `CanvasPosition = 10000`) fängt `MouseWheel` ohne Kamera-Zoom ab; `Window:PushScrollLock`/`PopScrollLock` sperrt alle UI-`ScrollingFrame`s + CAS-Lock; `isWheelInteractive` blockt Hintergrund-Wheels bei aktivem Popover/Dialog; `IgnoreGuiInset`-korrigierte `GetMouseLocation`-Bounds (`ScreenGui.AbsolutePosition = {0, -58}`) + volle `WheelsBody`-Breite beheben den 58px-Versatz.
- **Verifikation:** Live auf `qay_1098` (`PID 24740`) inklusive offener `Time`- & `Date`-Popovers (`BackgroundTransparency = 0`, `ScrollLock`, 0 Konsolenfehler) → [[13_Dialogs_Steppers_LinearSliders_Pickers_And_SplitLayouts]].

## Eintrag #16 — 2026-12-05: Apple HIG Notifications, Live Activities, Snippets & Navigation (`Notification.lua`, `Window.lua`)
- **Idee / Entscheidung:** Ausbau des Benachrichtigungssystems anhand der Apple HIG für *Notifications*, *Live Activities* und *Snippets*:
  - **Action-Buttons:** Max. **2** Buttons nebeneinander pro Notification (`Primary` Blue / `Default` / `Destructive`), mit `Enable`, `Navigate`/`Target`/`Tab`, `Callback`, `KeepOpen` & Hover-Pause.
  - **Bereinigte Monochrom-Optik:** Alle Notification-Icons weiß (`TextPrimary`), kein Status-Pill-Streifen und kein buntes Badge-Feld oben rechts (nur schlichter `Timestamp` / plain Timer `00:00`).
  - **Live Activities & Snippets:** `Window:LiveActivity` (persistent, `Id`-Deduplizierung, `Timer`, `Progress`-Bar, `Update`/`SetProgress`/`End`), `Window:Snippet`, `Window:NavigateTo` (Restaurierung, Tab-Wechsel, Smooth-Scroll + `SearchRowHighlight`) und `Window:RequireSetting` (prüft Pflicht-Flags und öffnet direkt „Enable Now“ + „Show Setting“).
- **Verifikation:** Live auf `qay_1098` (`Custom Speed Required` → Tab-Sprung + `SearchRowHighlight` + Direkt-Aktivierung, `LiveActivity`, `Snippet`, Screenshots, 0 UI-Fehler) → [[14_Action_Notifications_LiveActivities_Snippets_And_Pointers]].

## Eintrag #17 — 2026-12-05: Light-Mode Primary Button Fix (`Button.lua`, `Dialog.lua`)
- **Idee / Entscheidung:** Im `MacBookWhite` Light Mode renderten `Primary`-Buttons (`Apply`, `Run`) wegen `PillPrimaryBg` (`RGB 40, 40, 44`) schwarz. `Primary`/`Accent` in `Button.lua` & `Dialog.lua` binden jetzt sauber an `ToggleOnBg` (Apple Blue `0, 122, 255` Light / `10, 132, 255` Dark) mit weißem Text (`darkCount = 0` auf `qay_1098` im `MacBookWhite`-Theme per Screenshot bestätigt).

## Eintrag #18 — 2026-12-05: Apple macOS `@2x` Pointer-System (`src/Utils/Pointer.lua`)
- **Idee / Entscheidung:** Umsetzung der Apple *Pointing Devices* HIG (`PointingHand` `38×38`, `OpenHand` `38×38`, `ClosedHand` `36×36`, `IBeam` `36×36`, `Crosshair` `34×34`, `Disappearing` `40×40` — Creator-Hub Decal-IDs auf reale Image-Texture-IDs aufgelöst + `PreloadAsync` + `rbxthumb://`-Fallback), während `Default` gezielt auf dem nativen **Roblox Standard-Cursor** bleibt.
- **Theme-Adaptiv (Dark vs. Light):** Im Dark Mode werden für `IBeam`, `Crosshair` und `Disappearing` die weißen Assets (`83278411243661` → `88548460544262`, `81344339903452`, `102391487013075` → `106877592126257`) genutzt, im Light Mode automatisch die dunkel gefüllten/weiß umrandeten Pendants (`Pointer.SetLightMode(theme.IsLight)`).
- **Integration:** Gebunden an alle UI-Controls, Slider, Textfelder (`IBeam`), Clear-Buttons (`Disappearing`), `ColorPicker`-Canvas (`Crosshair`), `Wheels` und `Titlebar`-Drag (`OpenHand` → `ClosedHand`); auf `Default`-Flächen und außerhalb der UI bleibt der normale Roblox-Cursor aktiv. Live auf `qay_1098` verifiziert (0 Konsolenfehler) → [[14_Action_Notifications_LiveActivities_Snippets_And_Pointers]].

---

---

## Vorlage für nächste Einträge (kopieren & ergänzen)

```markdown
## Eintrag #X — YYYY-MM-DD: <Kurztitel>
- **Idee / Entscheidung:** ...
- **Betroffene Module:** [[...]]
- **Asset-IDs / Werte / Screenshots:** ...
- **Nächster Schritt:** ...
```

---

## Parkplatz für kommende Ideen (Backlog)
- [ ] Genaue Asset-IDs für Tileable Noise Grain Texture & Soft-Shadow 9-Slice PNG testen & in `Assets/Textures/` ablegen.
- [ ] Icon-Atlas (SF-Symbols-Stil oder Lucide SVG→PNG Sheet) für `src/Icons/` festlegen.
- [ ] Decide: Soll die Traffic-Light-Reihe auch einen optionalen `"Compact Sidebar"` Collapse-Button bekommen?
- [ ] Decide: Optionaler `"Custom Background Image"` / Subtiler Wallpaper-Overlay im Window-Backdrop?
