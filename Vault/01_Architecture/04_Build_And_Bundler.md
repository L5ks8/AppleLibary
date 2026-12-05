---
title: Build & Bundler Pipeline
tags: [architecture, bundler, build, ci, loadstring]
---

# 04 — Bundler & Build-Pipeline (`src/` → `Dist/main.lua`)

Zurück zu [[00_Home]] | Vorherig: [[03_Lifecycle_And_State]] | Weiter zu [[01_Design_Philosophy]]

Während wir sauber getrennt in `src/` entwickeln, braucht ein Executor wie Volt am Ende **eine einzelne eigenständige Datei** (`Dist/AppleGlassUI.lua`), die sowohl per `loadstring(game:HttpGet(...))()` als auch per `execute-file` / `readfile` läuft.

---

## 1. Wie unser Virtual Module Bundler arbeitet

Statt einfache Text-Konkatenation zu machen (was sofort zu Namenskollisionen und Überschreiten des 200-`local`-Limits führt), verpackt `Build/Bundler/` jede `.lua`/`.luau`-Datei aus `src/` in eine gekapselte Factory-Funktion:

```lua
-- Generierter Header in Dist/AppleGlassUI.lua
local __MODULES = {}
local __CACHE = {}
local function __require(id)
    if __CACHE[id] ~= nil then
        return __CACHE[id]
    end
    local loader = __MODULES[id]
    assert(loader, "[AppleGlassUI] Missing bundled module: " .. tostring(id))
    local res = loader(__require)
    __CACHE[id] = res
    return res
end

__MODULES["Utils/Color"] = function(require)
    -- Original-Code von src/Utils/Color.lua
end
-- ... weitere Module ...
return __require("Core/Init")
```

### Vorteile dieses Formats
1. **Kein Register-Limit-Problem:** Jedes Modul hat seine eigenen 200 lokalen Register.
2. **Kein Rojo-Zwang für Endnutzer:** Funktioniert out-of-the-box in jedem Luau-Executor.
3. **Eindeutige Fehler-Traces:** Jede `__MODULES`-Deklaration enthält einen Kommentar `-- [[MODULE: src/...]]`, sodass Stacktraces leicht auf die Quelldatei rückverfolgt werden können.
4. **Entwicklungs-Support:** Im Studio / Rojo / lokalen Executor können dieselben `src/`-Dateien direkt ohne Anpassung genutzt werden, wenn ein einfacher Pfad-Resolver genutzt wird.

---

## 2. Automatisierte Checks in `Build/Scripts/`

Nach jedem Build laufen 3 Prüfungen verpflichtend:

| Check | Tool / Methode | Zielwert |
| :--- | :--- | :--- |
| **Syntax & Typen** | `luau-lsp.exe analyze --formatter=plain` | `SyntaxErrors == 0` |
| **Top-Level Locals** | Parser über Root-Scope des Bundles | `< 20` Top-Level `local`s |
| **Zyklische Requires** | Python-Graphcheck über `require("...")` | `0` Zyklen im DAG |
| **Bundle Smoke-Test** | Ausführen von `Examples/SmokeTest.lua` via MCP + `get-console-output` | `0` Runtime-Errors, UI sichtbar |

---

## 3. Versioning & Distribution

- **`Dist/AppleGlassUI.lua`:** Vollständige Version (inkl. Default-Themes, Standard-Icons, Built-in Glass-Engine).
- **`Dist/AppleGlassUI.min.lua`** *(optional Phase 7)*: Strip von Kommentaren und überflüssigem Whitespace für schnelleren Download/Loadstring-Start.
- **`src/Addons/*.lua`:** Sowohl separat ladbar (wie `Fluent` Addons) als auch optional direkt unter `Library.Addons` verfügbar.
