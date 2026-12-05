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
