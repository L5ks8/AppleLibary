---
title: Apple Hub — Master Knowledge Vault (MOC)
tags: [moc, apple-hub, blox-fruits, roblox, luau]
status: Active Development
created: 2026-12-05
---

# Apple Hub — Blox Fruits Knowledge Vault

> **Ziel:** Ein modularer, sauber strukturierter Blox-Fruits-Hub im Ordner `AppleHub/`, der auf unsere eigene **AppleGlassUI**-Library (`https://glass-ui.glassui-cdn.workers.dev/lib`) aufsetzt, per Python-Bundler in eine einzelne `Dist/AppleHub.lua`-Datei kompiliert wird und alle Erkenntnisse aus GitHub-Benchmarks sowie Live-Client-Tests festhält.

---

## Status-Dashboard

| Bereich | Status | Dokument |
| :--- | :--- | :--- |
| GitHub Hub Benchmark | Abgeschlossen | [[01_GitHub_Hub_Benchmark]] |
| Ordner- & Modul-Architektur | Implementiert | [[02_Hub_Folder_Architecture]] |
| Blox Fruits Auto-Farm & Net API | Implementiert & Verifiziert | [[03_BloxFruits_AutoFarm_Mechanics]] |
| Hub Changelog & Lern-Log | Aktiv gepflegt | [[04_Hub_Changelog_And_Notes]] |

---

## System-Architektur

```mermaid
flowchart TD
    Init["Init (Entrypoint)"] --> Runtime["Core/Runtime (Hot-Reload & Cleanup)"]
    Init --> Config["Core/Config (JSON Save/Load)"]
    Init --> State["Core/State (Live Status)"]
    Init --> GlassUI["AppleGlassUI CDN (/lib)"]

    State --> AutoFarm["Modules/AutoFarm"]
    Quests["Data/Quests (Sea 1-3 + GuideModule)"] --> AutoFarm
    Movement["Modules/Movement (Tween & NoClip)"] --> AutoFarm
    Combat["Modules/Combat (Weapon, Buso, FastAttack)"] --> AutoFarm

    GlassUI --> AutoFarmTab["Tabs/AutoFarmTab"]
    GlassUI --> SettingsTab["Tabs/SettingsTab (Hotkey & Appearance)"]
    AutoFarmTab --> AutoFarm
    SettingsTab --> Config
```

---

## Navigation
- [[01_GitHub_Hub_Benchmark]] — Wie professionelle Blox-Fruits-Hubs auf GitHub (`tlredz/Scripts`, modulare Hub-Repos) aufgebaut sind
- [[02_Hub_Folder_Architecture]] — Aufbau von `AppleHub/`, Abhängigkeitsregeln, Hot-Reload & Bundler
- [[03_BloxFruits_AutoFarm_Mechanics]] — Verifizierte Blox-Fruits-Internals (`Quests`, `GuideModule`, `EnemySpawns`, `RE/RegisterAttack`, `RE/RegisterHit`, `Buso`)
- [[04_Hub_Changelog_And_Notes]] — Fortlaufendes Änderungs- und Erkenntnisprotokoll
- Zurück zum Haupt-Vault: [[00_Home]]
