---
title: AppleHub Ordner- & Modul-Architektur
tags: [architecture, bundler, hot-reload, apple-hub]
created: 2026-12-05
---

# AppleHub Ordner- & Modul-Architektur

## 1. Ordnerstruktur (`AppleHub/`)

```text
AppleHub/
├── src/
│   ├── Core/
│   │   ├── Runtime.lua        # Generations-Schutz (_G.AppleHub_Gen), Conns, Spawn, Cleanup
│   │   ├── Config.lua         # JSON Persistenz (AppleHub/config.json) & Defaults
│   │   └── State.lua          # Ephemerer Laufzeit-Status (StatusText, CurrentQuest, Window)
│   ├── Data/
│   │   └── Quests.lua         # Dynamische Sea 1-3 Quest-, NPC- & EnemySpawns-Auflösung
│   ├── Modules/
│   │   ├── Movement.lua       # Linear-Tween, RequestStreamAroundAsync, NoClip & Hover
│   │   ├── Combat.lua         # Weapon Equip, Auto Buso, FastAttack (Net Remotes + xor)
│   │   └── AutoFarm.lua       # Haupt-Farm-Loop, Quest-Abgabe/Abbruch, Bring Mob
│   ├── Tabs/
│   │   ├── AutoFarmTab.lua    # Status, Auto Farm Level, Weapon-Dropdown, Position/Speed
│   │   └── SettingsTab.lua    # Minimize Hotkey, Appearance, Config Save/Reset & Unload
│   └── Init.lua               # Einstiegspunkt: Config laden, GlassUI laden, Tabs aufbauen
├── Build/
│   └── Bundler/
│       └── bundle.py          # Kompiliert src/ → Dist/AppleHub.lua
└── Dist/
    └── AppleHub.lua           # Fertige Single-File-Ausführung
```

---

## 2. Strikte Abhängigkeitsreihenfolge
Der Bundler (`Build/Bundler/bundle.py`) packt alle Module deterministisch in `__APPLE_HUB_MODULES__` mit `__APPLE_HUB_CACHE__` und lokalem `__hub_require` (nur 3 Top-Level-Locals in `Dist/AppleHub.lua` → kein Register-Limit-Problem):

1. `Core/Runtime`
2. `Core/Config`
3. `Core/State`
4. `Data/Quests`
5. `Modules/Movement`
6. `Modules/Combat`
7. `Modules/AutoFarm`
8. `Tabs/AutoFarmTab`
9. `Tabs/SettingsTab`
10. `Init`

---

## 3. Hot-Reload & Konfigurations-Persistenz
- **Generation Guard:** `_G.AppleHub_Gen` wird bei jedem Start inkrementiert. Läuft noch eine alte Instanz, wird `_G.AppleHub_Cleanup()` aufgerufen (Connections trennen, BodyVelocity/NoClip stoppen, altes `AppleHubUI` aus `gethui()` / `CoreGui` / `PlayerGui` zerstören).
- **Config (`AppleHub/config.json`):** Nutzt `isfolder`, `makefolder`, `isfile`, `readfile`, `writefile` über `pcall`, sodass der Hub auch auf Executoren ohne Filesystem-Rechte sauber startet.
