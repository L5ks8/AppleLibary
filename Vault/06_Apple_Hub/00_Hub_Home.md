---
title: Apple Hub — Master Knowledge Vault (MOC)
tags: [moc, apple-hub, blox-fruits, roblox, luau]
status: Active Unified Hub
created: 2026-12-05
updated: 2026-12-06
---

# Apple Hub — Blox Fruits Knowledge Vault

> **Ziel:** Ein modularer, duplikatfreier Blox-Fruits-Hub im Ordner `AppleHub/`, der **Auto Farm (Level)**, **Prehistoric Island + Volcanic Magnet**, **Auto Dark Blade V3**, **Sea & Boat**, **Fruits** und **Discord Webhook** unter einer einzigen **AppleGlassUI**-Oberfläche (`AppleHubUI`, 8 Tabs) vereint und per `bundle.py` in `Dist/AppleHub.lua` kompiliert wird.

---

## Status-Dashboard

| Bereich | Status | Dokument |
| :--- | :--- | :--- |
| GitHub Hub Benchmark | Abgeschlossen | [[01_GitHub_Hub_Benchmark]] |
| Ordner- & Modul-Architektur (Unified) | Implementiert & Verifiziert | [[02_Hub_Folder_Architecture]] |
| Blox Fruits Auto-Farm & Net API | Implementiert & Verifiziert | [[03_BloxFruits_AutoFarm_Mechanics]] |
| Hub Changelog & Lern-Log | Aktiv gepflegt | [[04_Hub_Changelog_And_Notes]] |
| Prehistoric, Multi-Acc & Scripting Guide | Verifiziert | [[05_Prehistoric_MultiAcc_And_Scripting_Guide]] |

---

## System-Architektur (Unified Hub)

```mermaid
flowchart TD
    Init["Init.lua (Entrypoint)"] --> Core["Core: Runtime / Config / State / Webhook"]
    Init --> Data["Data: Constants / Quests"]
    Init --> GlassUI["AppleGlassUI CDN (/lib)"]

    Core --> Movement["Modules/Movement (Tween, FlyTo, Portal C)"]
    Core --> Combat["Modules/Combat (FastAttack, AimHook, Dragonstorm, Soul Guitar M1)"]
    Movement --> SeaBoat["Modules/SeaBoat (Shared Sea 2 & Sea 3 Boat/Event Engine)"]
    Combat --> SeaBoat

    SeaBoat --> Prehistoric["Modules/Prehistoric (+ Magnet + Multi-Acc)"]
    SeaBoat --> DarkbladeV3["Modules/DarkbladeV3 (+ Owner/Helper Peer-Sync)"]
    Combat --> AutoFarm["Modules/AutoFarm (Level Quests 1-3)"]
    Core --> Fruits["Modules/Fruits (Auto Roll/Store/Close UI)"]

    GlassUI --> Tabs["8 Deduplicated Tabs"]
    Tabs --> AutoFarmTab["Auto Farm"]
    Tabs --> PrehistoricTab["Prehistoric"]
    Tabs --> MagnetTab["Magnet"]
    Tabs --> DarkbladeTab["Dark Blade V3"]
    Tabs --> SeaBoatTab["Sea & Boat (Shared)"]
    Tabs --> FruitsTab["Fruits"]
    Tabs --> WebhookTab["Webhook (Shared)"]
    Tabs --> SettingsTab["Settings (Shared Team / Speed / UI)"]
```

---

## Navigation
- [[01_GitHub_Hub_Benchmark]] — Analyse realer Blox-Fruits-Hub-Repos (`tlredz/Scripts`, modulare Hub-Strukturen)
- [[02_Hub_Folder_Architecture]] — Vollständiges `AppleHub/src/`-Layout, Anti-Duplikat-Architektur & `MODULE_ORDER`
- [[03_BloxFruits_AutoFarm_Mechanics]] — Verifizierte Blox-Fruits-Internals (`Quests`, `GuideModule`, `EnemySpawns`, `RE/RegisterAttack`, `RE/RegisterHit`, `Buso`)
- [[04_Hub_Changelog_And_Notes]] — Fortlaufendes Änderungs- und Erkenntnisprotokoll (inkl. Unified Merge)
- [[05_Prehistoric_MultiAcc_And_Scripting_Guide]] — Komplettes Handbuch für Prehistoric/Lava/Golem, Multi-Acc Sync, Soul Guitar M1, Boot-Rule, Fruits & MCP-Workflow
- Zurück zum Haupt-Vault: [[00_Home]]
