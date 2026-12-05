---
title: Lifecycle, State & Hot-Reload Safety
tags: [architecture, lifecycle, hot-reload, signals, trove]
---

# 03 — Lifecycle, State-Management & Safe Hot-Reload

Zurück zu [[00_Home]] | Vorherig: [[02_Folder_Architecture]] | Weiter zu [[04_Build_And_Bundler]]

Eine moderne Roblox UI Library wird beim Entwickeln (und durch Nutzer) **häufig mehrfach nacheinander ausgeführt** (Hot-Reload). Dabei darf niemals alter UI-Schrott hängen bleiben — und fremde Scripts/Bridges (z. B. `roblox-mcp` oder bestehende Farm-Hubs) dürfen **niemals** gestört werden.

---

## 1. Namespace- & Generations-Isolation

Jede Library-Instanz bekommt eine eigene eindeutige Generation im Shared Environment (`(getgenv and getgenv()) or _G`):

```lua
local ENV_KEY = "AppleGlassUI_Runtime"
```

Beim Start:
1. Prüfe, ob `env[ENV_KEY]` bereits existiert und `Cleanup()` bereitstellt.
2. Falls ja: Rufe `pcall(prev.Cleanup)` auf und warte `task.wait(0.05)`, damit aktive Tweens/Blur-Teile sauber verschwinden.
3. Erzeuge eine neue lokale Generation `local gen = (prevGen or 0) + 1`.
4. Jede `Heartbeat`-, `Stepped`-, `InputBegan`- und `Tween`-Callback-Funktion prüft am Anfang:
   ```lua
   if not Runtime:IsAlive() then return end
   ```

> [!WARNING] Tabu für Cleanup
> **Niemals** blind `getconnections()` oder `getgc()` auf `CoreGui` oder `RunService` leeren. Dadurch würden externe Tools wie `roblox-mcp` oder andere aktive Scripts getrennt. Cleanup darf **ausschließlich** die in der eigenen `Trove`-Instanz registrierten Connections, Threads, Parts und `ScreenGui`s zerstören!

---

## 2. `ConnectionTrove` (Zero-Leak Pattern)

Jedes UI-Objekt (`Window`, `Tab`, `Section`, `Element`, `Overlay`) besitzt eine eigene `Trove`-Subinstanz, die hierarchisch an das Eltern-Objekt gebunden ist:

| Ressource | Cleanup-Methode beim `:Destroy()` |
| :--- | :--- |
| `RBXScriptConnection` | `:Disconnect()` |
| `thread` (via `task.spawn` / `task.delay`) | `pcall(task.cancel, th)` |
| `Tween` | `:Cancel()` & `:Destroy()` |
| `Instance` (`ScreenGui`, `Part`, `Blur`) | `:Destroy()` |
| `Spring`-Handle | `Scheduler:Unregister(handle)` |
| Custom `Signal` | `:Destroy()` (leert Listener-Tabelle) |

Wenn ein User auf den **roten macOS-Close-Button** klickt oder `Window:Destroy()` aufruft:
1. `Window` setzt `Alive = false`.
2. Root-`Trove:Clean()` läuft durch alle registrierten Tabs → Sections → Elements → Overlays → Glass-Camera-Parts.
3. Alle `Blur` / `DepthOfField`-Modifikationen werden exakt auf ihren Zustand **vor** UI-Start zurückgesetzt.

---

## 3. Leichtgewichtige `Signal`-Klasse

Für `:OnChanged(fn)` und interne Theme-Updates (`ThemeChanged:Fire(theme)`) nutzen wir einen eigenen schnellen `Signal`-Typ statt teurer `BindableEvent`-Instanzen:
- Keine Roblox-Instance-Allokation pro Element.
- Schutz per `task.spawn` oder `pcall`, sodass ein Fehler im User-Callback nicht die UI-Schleife crasht.
- Rückgabe eines Connection-Objekts mit `:Disconnect()`, das direkt ins Element-Trove wandert.

---

## 4. Zentrale `Options`- & `Flags`-Registry

Nach dem Vorbild von `Obsidian` und `Fluent` pflegt jedes `Window` (und optional die globale `Library.Options`) eine Flat-Map über den eindeutigen String-Flag:

```lua
Library.Options["AutoFarmToggle"]:SetValue(true)
local currentSpeed = Library.Options["TweenSpeed"].Value
```

### Regeln für Flags
- Doppelte Flags innerhalb eines `Window` werfen eine klare `warn()`-Meldung mit Hinweis, überschreiben aber nicht still den falschen Listener.
- Jedes Element speichert mindestens: `.Type`, `.Value`, `.Default`, `.Flag`, `:SetValue(val, silent)`, `:OnChanged(fn)`, `:SetVisible(bool)`, `:Lock(reason)`, `:Unlock()`.
- `silent = true` verhindert Endlos-Schleifen bei SaveManager-Loads oder gegenseitig verknüpften Toggles (z. B. `Tiki` ↔ `Hydra`).
