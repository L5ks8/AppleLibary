---
title: AppleHub Changelog & Erkenntnisse
tags: [changelog, apple-hub, notes]
created: 2026-12-05
---

# AppleHub Changelog & Erkenntnisse

## Eintrag #1 — 2026-12-05: Initiales AppleHub-Grundgerüst (`Settings` + `Auto Farm` Tabs)
- **Idee / Entscheidung:** Aufbau eines eigenen, sauberen Blox-Fruits-Hubs unter `AppleHub/` auf Basis von `AppleGlassUI` CDN (`https://glass-ui.glassui-cdn.workers.dev/lib`) statt monolithischer Single-File-Entwicklung.
- **Erstellte Module:**
  - `Core/`: `Runtime.lua`, `Config.lua` (`AppleHub/config.json`), `State.lua`
  - `Data/`: `Quests.lua` (dynamisches Joining aus `ReplicatedStorage.Quests`, `GuideModule.Data.NPCList`, `EnemySpawns`)
  - `Modules/`: `Movement.lua` (Linear-Tween, `NoClip`, `BodyVelocity` Hover), `Combat.lua` (`WeaponType`-Equip, `Buso`, 2026 `RegisterAttack`/`RegisterHit` Fast Attack), `AutoFarm.lua` (Auto Quest, Bring Mob, Position `Above`/`Behind`/`Below`)
  - `Tabs/`: `AutoFarmTab.lua` (`Auto Farm Level`, `Weapon` Dropdown, Combat- & Position-Settings), `SettingsTab.lua` (`Minimize Hotkey`, `Appearance`, Config `Save`/`Reset`/`Unload`)
  - `Build/Bundler/bundle.py` → `Dist/AppleHub.lua`
- **Gelernt & Dokumentiert:** Siehe [[01_GitHub_Hub_Benchmark]] & [[03_BloxFruits_AutoFarm_Mechanics]] (`ToggleKey = Enum.KeyCode.F15`-Regel, `GuideModule` NPC-Join, Boss-Quest-Filter, `EnemySpawns` Stripping).
- **Nächster Schritt:** Ausbau weiterer Tabs (Teleport, Fruit/Gacha, ESP, Stats, Sea Events) auf derselben modularen `AppleHub/src/`-Basis.

## Eintrag #2 — 2026-12-05: `auto_darkblade_v3.lua` Multi-Account Sync, Submerged Sea Beast & Dragonstorm Fixes
- **Submerged Sea Beast Handling:** Wenn ein Sea Beast abtaucht und `HumanoidRootPart` auf `(0, -1000000, 0)` springt (`IsRootSubmerged`, `GetEffectiveSeaPos`), wechselt die Navigation statt blind weiterzufahren auf kontrolliertes Auftauch-Baiting (`SeaMobStuckUntil`) mit Vorrang für echte Sea Events vor gegnerischen Booten.
- **Dragonstorm Sustained Attack & Overheat-Weaving:** Schnelleres Throttling (`0.082s`), Ziel-Hitparts (`Cube.008` / `RootPart`) und integriertes Overheat-/Skill-Weaving in `FireDragonstorm`.
- **3-Account Race-Free Koordination (`L5ks8`, `Jdjdjdjduwbdb`, `qay_1098`):** Synchronisation über eigene Peer-Dateien (`PH_DBV3_Peer_<jobId>_<Name>.json`), sodass Darkbeard in Graveyard/Dark Arena erst gespawnt und angegriffen wird, wenn der Main-Account ebenfalls bereit/vor Ort ist und alle 3 Accounts bei Darkbeard angekommen sind. Verifiziert auf allen 3 Accounts (`0` Fehler).
