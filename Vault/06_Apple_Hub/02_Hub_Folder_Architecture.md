---
title: AppleHub Ordner- & Modul-Architektur
tags: [architecture, bundler, hot-reload, apple-hub, blox-fruits]
created: 2026-12-05
updated: 2026-12-06
---

# AppleHub Ordner- & Modul-Architektur

> Seit dem Unified-Merge befinden sich **Auto Farm (Level)**, **Prehistoric Island**, **Volcanic Magnet**, **Auto Dark Blade V3**, **Sea & Boat**, **Fruits** und **Webhook** gemeinsam in einer einzigen, duplikatfreien Modul-Struktur unter `AppleHub/`.

---

## 1. Vollständiges Ordner-Layout (`AppleHub/`)

```text
AppleHub/
├── src/
│   ├── Core/
│   │   ├── Runtime.lua        # _G.AppleHub_Gen Guard, Legacy-GUI Cleanup, Anti-AFK, Conns/Spawn/Cleanup
│   │   ├── Config.lua         # Einheitliche JSON-Persistenz (AppleHub/config.json) & Skill-Filter
│   │   ├── State.lua          # Ephemerer Laufzeit-Status, PushNotify & ActivateExclusiveMode()
│   │   └── Webhook.lua        # Gemeinsamer Discord-Webhook-Sender (Prehistoric, Magnet, Fruits, DB V3)
│   ├── Data/
│   │   ├── Constants.lua      # Sea 1-3 PlaceIds, Boat/Skill-Listen, Koordinaten, JoinTeam & TravelToSea
│   │   └── Quests.lua         # Dynamische Sea 1-3 Quest-, NPC- & EnemySpawns-Auflösung
│   ├── Modules/
│   │   ├── Movement.lua       # AutoFarm TweenTo + FlyTo (Linear-Step + Portal C), Hover, ForceUnseat, NoClip
│   │   ├── Combat.lua         # WeaponType Equip, Buso, FastAttack (xor), AimHook, Dragonstorm & Soul Guitar M1
│   │   ├── SeaBoat.lua        # Gemeinsamer BoatGhost, BoatProtect, Enemy-Boat-Evasion & Sea-Event-Kampf
│   │   ├── AutoFarm.lua       # Level-Farm-Loop, Quest-Abgabe/Abbruch, Bring Mob
│   │   ├── Fruits.lua         # Auto Roll, Auto Store, Auto Close UI, Auto Grab, Instant Grab (Dropped) & Auto Hop
│   │   ├── Prehistoric.lua    # Prehistoric Island, Auto Remove Lava, Lava Golem, Magnet-Farm & Multi-Acc Sync
│   │   └── DarkbladeV3.lua    # Dark Blade V3 Owner/Helper Peer-Sync, Chest/SeaBeast Fist-Farm & Dark Arena
│   ├── Tabs/
│   │   ├── AutoFarmTab.lua    # Level Farm Status, Weapon, Combat- & Position-Controls
│   │   ├── PrehistoricTab.lua # Auto Prehistoric, Volcanic Magnet & Dojo-Trees, Multi-Acc Sync, Volcano & Rewards
│   │   ├── DarkbladeTab.lua  # Dark Blade V3 Status, Owner/Helper Role, Task & Partner-Dropdown
│   │   ├── SeaBoatTab.lua     # Ein gemeinsamer Sea-&-Boat-Tab (Portal C, Boat, Speed/Height, Protect/Evade/Dragonstorm)
│   │   ├── FruitsTab.lua      # Auto Roll, Auto Store, Auto Grab, Instant Grab (Dropped) & Auto Hop (Auto-Close aktiv)
│   │   ├── WebhookTab.lua     # Zentrale Discord-Webhook-Konfiguration + Event-Filter für den ganzen Hub
│   │   ├── ConfigTab.lua      # Navigation (Portal C, Tween Speed), Team, Active-Config-Info & Reset Defaults
│   │   └── SettingsTab.lua    # Window Controls (Minimize Hotkey, Unload Hub) & Appearance
│   └── Init.lua               # Einstiegspunkt: Legacy-Cleanup, Window, Obertabs + aufklappbares Sea Events-Menü, Watchers & Loops
├── Build/
│   └── Bundler/
│       └── bundle.py          # Kompiliert src/ → Dist/AppleHub.lua
└── Dist/
    └── AppleHub.lua           # Einzige fertige Single-File-Ausführung (~311 KB)
```

---

## 2. Executor-Workspace Ordnerstruktur (`AppleHub/`)

Alle Hub-Dateien sowie sämtliche Standalone-Skripte speichern strukturiert unter `AppleHub/`:

```text
AppleHub/
├── <PlayerName>-config.json     # Per-Account Hub-Config (z. B. qay_1098-config.json), immer automatisch gespeichert
├── AutoLevi/
│   ├── <PlayerName>-config.json # Standalone levi.lua Config
│   └── status_<Name>.json       # Crew Bribe/Cooldown Sync
├── DarkbladeV3/
│   ├── <PlayerName>-config.json # Standalone auto_darkblade_v3.lua Config
│   ├── sync_<JobId>.json        # Shared Job Sync (Hub + Standalone)
│   └── peer_<JobId>_<Name>.json # Peer Telemetry (Hub + Standalone)
├── Prehistoric/
│   ├── <PlayerName>-config.json # Standalone prehistoric_island.lua Config
│   └── multi_<JobId>_<Uid>.json # Multi-Account Sync (Hub + Standalone)
└── Fruits/
    └── hop_history.json         # Auto-Hop Server-Verlauf
```

---

## 3. Anti-Duplikat-Design & Gemeinsame Layer

Beim Zusammenführen von `prehistoric_island.lua` und `auto_darkblade_v3.lua` in `AppleHub` wurden sämtliche doppelten UI-Tabs, Buttons, Slider und Engine-Funktionen eliminiert:

0. **Hierarchische Navigation (`Window:AddGroup` / `Tab:AddSubTab`):**
   - `Sea Events` ist als einklappbarer Obertab mit `GroupChevron` (ohne Zahnrad-Icon) angelegt (`Expanded = false` beim Start) und bündelt die Untertabs **Prehistoric** (inkl. Volcanic Magnet & Materials) und **Sea & Boat** unter einer eingerückten `TreeGuide`-Seitenleiste (`SubNavGroup_Sea Events` → `SubListHolder`).
1. **Ein gemeinsamer `Sea & Boat` Tab (`Tabs/SeaBoatTab.lua`) + `Modules/SeaBoat.lua`:**
   - Steuert `BoatName`, `BoatSpeed`, `BoatHeight`, `ProtectBoat`, `EvadeEnemyBoats`, `AttackSeaEvents` und `UseDragonstorm` für **Prehistoric Island (Sea 3)** und **Dark Blade V3 (Sea 2)** gemeinsam (`Portal C Gateway Warp` liegt zentral im `Config`-Tab).
2. **Zentraler `Config` Tab (`Tabs/ConfigTab.lua`) & aufgeräumter `Settings` Tab (`Tabs/SettingsTab.lua`):**
   - **`Config`:** Bündelt `Navigation` (**`Portal C Gateway Warp`**, `Flight / Tween Speed`), `Team` (`Auto Join Team`, `Team`: `Marines`/`Pirates`) und `Profile` (`Active Config` Info + `Reset Defaults` mit Confirm-Dialog); speichert Änderungen immer automatisch in `AppleHub/<PlayerName>-config.json`.
   - **`Settings`:** Bündelt `Controls` (`Minimize Hotkey`, `Unload Hub` mit Confirm-Dialog) und `Appearance` (`Theme`, `Glass Quality`, `Background Blur`, `Window Transparency`, `Background Dimming`).
3. **Ein gemeinsames Combat- & Hook-Modul (`Modules/Combat.lua`):**
   - Ein einziger `__namecall`-`AimHook`, eine `FastAttack` / `FastAttackMob`-Net-Implementierung (inkl. XOR-Obfuscated Remote), eine `Dragonstorm`-Overheat-Schleife und eine `Soul Guitar M1`-Exklusivlogik.
4. **Exklusive Modus-Steuerung (`State.ActivateExclusiveMode`):**
   - Aktiviert man `Auto Farm Level`, `Auto Prehistoric Island` oder `Auto Dark Blade V3`, werden die jeweils anderen Haupt-Flug-Modi sauber deaktiviert und gestoppt, damit zwei Flugschleifen niemals gleichzeitig um `HumanoidRootPart.CFrame` kämpfen.
   - `Fruits` (`Auto Store`, `Auto Roll`, `Auto Close UI`), `Auto Remove Lava` und `Webhook` laufen kollisionsfrei im Hintergrund weiter.

---

## 4. Strikte Abhängigkeitsreihenfolge (`MODULE_ORDER` in `bundle.py`)

Der Bundler (`Build/Bundler/bundle.py`) packt alle **22 Module** deterministisch in `__APPLE_HUB_MODULES__` mit `__APPLE_HUB_CACHE__` und lokalem `__hub_require` (jede Moduldatei läuft in ihrer eigenen Closure → kein Luau-`200 local`-Registerlimit):

1. `Core/Runtime`
2. `Data/Constants`
3. `Core/Config`
4. `Core/State`
5. `Core/Webhook`
6. `Data/Quests`
7. `Modules/Movement`
8. `Modules/Combat`
9. `Modules/SeaBoat`
10. `Modules/AutoFarm`
11. `Modules/Fruits`
12. `Modules/Prehistoric`
13. `Modules/DarkbladeV3`
14. `Tabs/AutoFarmTab`
15. `Tabs/PrehistoricTab`
16. `Tabs/DarkbladeTab`
17. `Tabs/SeaBoatTab`
18. `Tabs/FruitsTab`
19. `Tabs/WebhookTab`
20. `Tabs/ConfigTab`
21. `Tabs/SettingsTab`
22. `Init`

---

## 5. Hot-Reload, Legacy-Cleanup & Persistenz
- **Generation Guard & Legacy-Schutz:** `Runtime.StartNewSession()` inkrementiert `_G.AppleHub_Gen`, ruft vorhandene `_G.AppleHub_Cleanup()`, `_G.PH_Prehistoric_Cleanup()` und `_G.DBV3_Cleanup()` auf und entfernt alte `AppleHubUI`-, `Prehistoric_GlassUI`- sowie `DBV3_GlassUI`-ScreenGuis aus `gethui()` / `CoreGui` / `PlayerGui`.
- **Per-Account Auto-Save Config (`AppleHub/<PlayerName>-config.json`):** Einheitliche JSON-Speicherung über `pcall` mit automatischer Migration von Legacy-Pfaden sowie Validierung von Skill-Listen (`VolcanicSkills`, `TreeSkills`) und Team-Account-Arrays (`PreMultiAccounts`).
- **Saubere UI-Konvention:** Keine beschreibenden Untertitel (`Description`) und keine erklärenden Klammerzusaetze (`(...)`) auf Controls; destruktive Aktionen (`Reset Defaults`, `Unload Hub`) fragen über `window:Dialog` nach Bestätigung.
- **Verwandt:** [[00_Hub_Home]] · [[05_Prehistoric_MultiAcc_And_Scripting_Guide]]
