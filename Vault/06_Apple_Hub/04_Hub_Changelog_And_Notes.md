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

## Eintrag #3 — 2026-12-06: `prehistoric_island.lua` Vollausbau, Live-Fixes & Scripting-Guide
- **Prehistoric Island & Event-Logik:**
  - Direkter Anflug auf `Core.ActivationPrompt`, exakte VFX-Prüfung auf `VolcanoRocks` (`Specs`/`Glow.Enabled` statt abgekühltem `Material.Neon`), direkter `~5`-Stud-Abstand am Stein und sofortiger Abbruch auf `Lava Golem` (ohne `lavaSafeY`-Höhenfehler `Y+7` direkt über dem Golem), danach `FlyToRelicAndWait`.
  - **Auto Remove Lava:** Neutralisiert gezielt alle `10` verifizierten `TouchInterest`-Lava-Parts (`Core.InteriorLava`, `PrehistoricIsland.Lava`, `Model.Model.Lava`), ohne Terrain-Meshes (`lavacastle_Cylinder`, `fixedvolcano_Plane`) zu beschädigen (`touchesAfter = 0`, live verifiziert).
  - **Kein vorzeitiger Auto-Reset:** `>= 45s` Startschutz gegen `HideLabels`, `>= 4s` Event-Ende + `10s` Nachlaufzeit für Eggs & Bones, `_WorldOrigin`-Scan und `RewardFailCount`-Schutz.
- **Magnet, Bäume, Boot & Multi-Acc:**
  - `InvDataConfirmed` vor Mansion/Hydra-Flug; `Soul Guitar M1` inkl. Auto-Equip und Exklusiv-Modus (keine anderen Skills, wenn aktiv) für Bäume und Vulkan-Steine.
  - Baum-Filter auf kleine Dojo-/Plateau-Bäume statt riesiger `48.3`-Stud-`Basalt`-Bäume; verlassenes eigenes Boot `> 500` Studs von Tiki Outpost wird ignoriert und direkt neu gespawnt (`Senor_Beast` live verifiziert).
  - Multi-Acc JSON Sync + durchsuchbares `MultiAccounts`-Dropdown + Follower-Einstieg auf Passagiersitze.
- **Webhook & Fruits Tabs:**
  - Neuer `Webhook`-Tab (URL, Ping, Test-Button, Event-Filter, Server-JobId) und neuer `Fruits`-Tab (`Auto Roll Fruit` über `RF/GachaNetworkRF`, `Auto Store Fruits` über `EatRemote` + `CommF_("StoreFruit")`, `Auto Close Fruit/Gacha UI` über `ModelPopup.CloseButton` & `GachaWindow:Close`).
- **Doku:** Alles inklusive Best-Practice-Workflow festgehalten in [[05_Prehistoric_MultiAcc_And_Scripting_Guide]].

## Eintrag #4 — 2026-12-06: Unified AppleHub Merge (`Auto Farm` + `Prehistoric` + `Dark Blade V3` + `Fruits` + `Webhook`)
- **Architektur-Merge:** Alle Logiken aus `prehistoric_island.lua` und `auto_darkblade_v3.lua` wurden vollständig in die modulare `AppleHub/src/`-Ordnerstruktur überführt (`22` Module im `bundle.py`, Buildgröße `300.480` Zeichen in `Dist/AppleHub.lua`).
- **Neue & erweiterte Shared-Layer:**
  - `Core/Runtime.lua` räumt zusätzlich alte Standalone-Instanzen (`_G.PH_Prehistoric_Cleanup`, `_G.DBV3_Cleanup`, `Prehistoric_GlassUI`, `DBV3_GlassUI`) ab.
  - `Core/Webhook.lua` bündelt alle Discord-Benachrichtigungen (Prehistoric, Magnet, Fruits, Darkbeard / Dark Blade V3).
  - `Data/Constants.lua` hält Sea-Erkennung, Team-Join, Sea-Teleports und alle Koordinaten/Listen an einer Stelle.
  - `Modules/Movement.lua`, `Modules/Combat.lua` & `Modules/SeaBoat.lua` stellen eine einzige Physik-, AimHook-, Dragonstorm-, Soul-Guitar-M1-, BoatGhost-, Protect-Boat- und Sea-Event-Engine für Sea 2 & Sea 3 bereit.
- **Null Duplikate in der UI (8 Tabs):** `Auto Farm`, `Prehistoric`, `Magnet`, `Dark Blade V3`, `Sea & Boat` (shared), `Fruits`, `Webhook` (shared) und `Settings` (shared Team, globaler Flight/Tween-Speed, Hotkey, Appearance & Config).
- **Exklusiv-Schutz (`State.ActivateExclusiveMode`):** Schaltet automatisch kollidierende Flug-Modi (`Auto Farm Level` vs. `Auto Prehistoric Island` vs. `Auto Dark Blade V3`) gegenseitig aus, während `Fruits`, `Auto Remove Lava` und `Webhook` parallel weiterlaufen.
- **MCP-Live-Verifikation (`qay_1098` & `Jdjdjdjduwbdb`):** Beide Clients liefen sauber mit `AppleHubUI`, exakt `0` doppelten UI-Titeln, sauber gestapelter Sidebar (`Y=350..560`, `h=28`) und `0` Hub-Fehlern im Developer-Console-Output.

## Eintrag #5 — 2026-12-06: Fruits-Tab Ausbau (`Auto Grab`, `Instant Grab Dropped`, `Auto Hop`, automatisches UI-Schließen)
- **Kein Toggle für Auto Close UI:** `Fruits.CloseGachaRewardPopup()` (`PlayerGui.ModelPopup.CloseButton` & `GachaWindow:Close`) läuft ab sofort immer automatisch ohne UI-Toggle.
- **`Auto Grab Fruit`:** Scannt `workspace` nach gedroppten `Tool`-Früchten und natürlich gespawnten `Model`-Früchten und fliegt per `Movement.FlyTo` + `firetouchinterest` zum Einsammeln hin.
- **`Instant Grab Fruit` (nur Player-Dropped):** Greift ausschließlich auf vom Spieler gedroppte `Tool`-Früchte (`playerDropped == true`) über `firetouchinterest` aus jeder Distanz sofort zu (vermeidet Anti-Cheat-Fehler bei Server-Spawn-`Model`s).
- **`Auto Hop Grab Fruit`:** Prüft `workspace` auf Früchte; nach `4.5s` ohne Frucht lädt der Client über `https://games.roblox.com/v1/games/<PlaceId>/servers/Public` freie Server (mit `AppleHub/fruit_hop_history.json`-Verlaufsfilter) und teleportiert über `TeleportService`.

## Eintrag #6 — 2026-12-06: Aufklappbare Ober- & Untertabs in `Ui Libary` (`AppleGlassUI`) + `Sea Events`-Gruppe in `AppleHub`
- **`Ui Libary` (`src/Components/Tab.lua` & `src/Components/Window.lua`):**
  - Neue Methoden `Window:AddGroup(cfg)`, `Tab:AddSubTab(cfg)` und `Tab:SetExpanded(expanded, immediate)` für hierarchische, einklappbare Sidebar-Navigation ohne Zahnrad-Icon (`GroupChevron` per `Icons.Chevron`: `Rotation = -90` eingeklappt, `0` aufgeklappt).
  - Jede Gruppe rendert einen direkt darunterliegenden `SubNavGroup_<Title>`-Container mit `1px` `TreeGuide`-Linie (`x = 604`) und eingerückten `26px`-Subtab-Buttons in `SubListHolder` (`x = 610` vs. `590` bei Top-Level-Tabs).
  - Ein Klick auf den Obertab klappt die Untertabs geschmeidig aus bzw. ein; wird ein Untertab gewählt, klappt die zugehörige Elterngruppe automatisch auf und der Header zeigt den Breadcrumb `<Parent>  ›  <SubTab>` (z. B. `Sea Events  ›  Prehistoric`).
- **Cloudflare Worker (`glass-ui`):** Sauberes Bundle (`352.120` Bytes UTF-8, SHA-256 `3b42aa59...`) auf `https://glass-ui.glassui-cdn.workers.dev/lib` deployed und über HTTP 200 sowie Roblox `HttpGet` verifiziert.
- **AppleHub Integration (`Init.lua` & `PrehistoricTab`/`SeaBoatTab`):**
  - Neuer Obertab `Sea Events` (`Window:AddGroup({ Title = "Sea Events", Expanded = false })`) fasst **Prehistoric** (inkl. aller Volcanic-Magnet-Steuerungen aus dem ehemaligen `MagnetTab`) und **Sea & Boat** zusammen; `MagnetTab.lua` entfernt (jetzt `21` Module, Build `314.270` Zeichen in `Dist/AppleHub.lua`).
- **MCP-Live-Verifikation (`qay_1098` @ Sea 3):** `AppleHubUI` in `gethui()` gestartet (`_G.AppleHub_Gen = 9`), `0` Hub-/UI-Fehler im Console-Output; nur noch die `2` Untertabs `SubNav_Prehistoric` (`y=410.5`) und `SubNav_Sea & Boat` (`y=438.5`), fehlendes Zahnrad-Icon (`gearMatches = {}`), Breadcrumb `Sea Events  ›  Prehistoric` und alle Magnet-Controls (`Volcanic Magnet & Materials`, `Craft Telemetry`, `Auto Craft Volcanic Magnet`, `Small Dojo Tree Skills`, `Craft Volcanic Magnet Now`, `Join Third Sea`) im `Prehistoric`-Tab live bestätigt.

## Eintrag #7 — 2026-12-06: Clean UI (ohne Klammern/Descriptions), Confirm-Dialogs & saubere `AppleHub/`-Ordnerstruktur
- **Settings & Confirm-Screens (`Tabs/SettingsTab.lua`, `Core/Config.lua`):**
  - `Auto Save Config` und `Save Config` entfernt — `Config.Set()` speichert Änderungen immer automatisch.
  - `Reset Defaults` und `Unload Hub` zeigen jeweils den macOS-Confirm-Dialog (`window:Dialog` mit `Reset Defaults?` / `Unload Apple Hub?`) vor der Ausführung.
- **UI aufgeräumt (alle 7 `Tabs/*.lua`):**
  - Sämtliche `Description`-Untertitel und erklärende Klammern `(...)` in Control-Titeln, Placeholdern und Optionen (z. B. `Protect Boat`, `Attack Sea Events`, `Use Dragonstorm`, `Sync Accounts`, `Ping User ID`) entfernt (`AppleHub/Dist/AppleHub.lua` neu gebaut: `311.835` Zeichen).
- **Saubere Ordnerstruktur unter `AppleHub/` (Hub & Standalone-Skripte):**
  - **Hub:** Per-Account Config direkt als `AppleHub/<PlayerName>-config.json` (z. B. `AppleHub/qay_1098-config.json`), Sync-/Verlaufsdaten sauber in `AppleHub/Prehistoric/multi_*.json`, `AppleHub/DarkbladeV3/{sync,peer}_*.json`, `AppleHub/Fruits/hop_history.json` + angelegtem `AppleHub/AutoLevi/`.
  - **Standalone-Skripte (`levi.lua`, `prehistoric_island.lua`, `auto_darkblade_v3.lua`):** Nutzen statt verstreuter Root-/`PornHub/`-Dateien automatisch `AppleHub/AutoLevi/`, `AppleHub/Prehistoric/` bzw. `AppleHub/DarkbladeV3/` mit `<PlayerName>-config.json` und einmaliger Alt-Migration.
- **MCP-Live-Verifikation (`qay_1098` @ Sea 3):** `AppleHubUI` (`_G.AppleHub_Gen = 11`) live geprüft: alle `5` Ordner + `AppleHub/qay_1098-config.json` erstellt, `descLabels = {}`, `Auto Save Config` / `Save Config` entfernt, beide Confirm-Dialoge (`Reset Defaults?`, `Unload Apple Hub?`) getestet, `0` Hub-/UI-Fehler.

## Eintrag #8 — 2026-12-06: Neuer `Config`-Tab (`Tabs/ConfigTab.lua`) & Bereinigung von `Sea & Boat`
- **Verschiebung aus `Sea & Boat` in `Config`:** **`Portal C Gateway Warp`** (zusammen mit `Flight / Tween Speed`, `Auto Join Team`, `Team`, `Active Config`-Anzeige und `Reset Defaults` inkl. Confirm-Dialog) in den neuen Top-Level-Tab **`Config`** verschoben (`Tabs/ConfigTab.lua`).
- **`Sea & Boat` & `Settings` fokussiert:** `SeaBoatTab` startet sauber mit `Boat & Navigation` (`Boat Model`, `Boat Sail Speed`, `Boat Hover Height`), `SettingsTab` behält `Controls` (`Minimize Hotkey`, `Unload Hub` inkl. Confirm-Dialog) & `Appearance` (`22` Module, Build `312.653` Zeichen in `Dist/AppleHub.lua`).
- **MCP-Live-Verifikation (`qay_1098` @ Sea 3):** `AppleHubUI` (`_G.AppleHub_Gen = 13`) mit `Nav_Config` (`order=600`), `portalCount = 1` im `Config`-Tab, `Shared Boat & Navigation` entfernt (`sharedBoatHeaderCount = 0`), `descCount = 0` und `0` Hub-/UI-Fehlern verifiziert.

## Eintrag #9 — 2026-12-06: Einzeilige simple Status-Texte & Entfernung manueller Fruit-Buttons
- **Simple Status-Anzeigen (`Modules/Prehistoric.lua`, `Core/State.lua`, `Tabs/*.lua`):**
  - `Prehistoric` (`Status`): zeigt statt 3 Zeilen nur noch einen klaren Einzeiler (`Idle` / `Finding Prehistoric` / `Attacking Prehistoric`).
  - `Volcanic Magnet & Materials` (`Magnet Status`): ersetzt die alte 3-Zeilen-`Craft Telemetry` durch `Idle` / `Farming Materials` / `Crafting` / `Crafted` (`State.MagnetSimpleStatus`).
  - Auch `Fruits` (`Idle` / `Finding Fruits` / `Rolling Fruit` / `On Cooldown` ohne Countdown-Zeit / `Grabbing Fruit` / `Hopping Server`), `Dark Blade V3`, `Webhook` und `Config` nutzen jetzt kompakte Einzeiler; Status-Sektionen/Titel einfach als `Status` benannt.
- **Redundante Buttons entfernt (`Tabs/FruitsTab.lua`, `Tabs/DarkbladeTab.lua`, `Tabs/PrehistoricTab.lua`):** `Roll Fruit Now`, `Store All Fruits Now`, `Server Hop Now`, `Switch Task to Chest`, `Join Second Sea`, `Craft Volcanic Magnet Now` und `Join Third Sea` entfernt (`Auto Craft`, `Auto Roll`, `Auto Store`, `Auto Hop Grab`, das `Fist Farm Task`-Dropdown und automatische `PromptWrongSeaJoin`-Dialogs decken alles ab).
- **MCP-Live-Verifikation (`qay_1098` @ Sea 3):** Bundle neu gebaut (`310.676` Zeichen in `Dist/AppleHub.lua`), `AppleHubUI` (`_G.AppleHub_Gen = 27`) live geprüft: `oldHeaders = {}`, `initialFruitStatus = "Idle"`, `hasCraftBtn = false`, `hasJoinSea3Btn = false`, `Instant Grab Fruit` zeigt Hinweis `"Only works for player-dropped fruits"`, `Instant Kill Golem` zeigt Hinweis `"May be bugged"`, `Sea & Boat` Labels gekürzt zu `Boat`, `Boat Speed`, `Boat Fly Height`, `0` Hub-/UI-Fehler.

## 2026-12-06 — Auto Farm Level Portal Teleport (Sea 1–3)
- **`Constants.lua` & `State.lua`:** `GATEWAY_ISLANDS_SEA1`, `GATEWAY_ISLANDS_SEA2` & erweiterte `GATEWAY_ISLANDS_SEA3` (inkl. `Turtle Mountain`, `Submerged Island`, `Christmas Land`) als `GATEWAY_ISLANDS_BY_SEA` sowie `ENTRANCE_PORTALS_BY_SEA` (Sea 1 Underwater/Upper Sky, Sea 2 Cursed Ship/Swan Room, Sea 3 Castle/Mansion/Hydra via `CommF_("requestEntrance")`) hinterlegt (`State.LastEntranceTryAt` / `LastEntranceFailAt`).
- **`Movement.lua` & `Quests.lua`:** `Movement.TryPortalTeleport` für alle 3 Seas freigeschaltet inkl. dynamischem Button-Fallback im Gateway-UI, automatischem Re-Equip der vorherigen Waffe, sauberer `flyNoClip`-Wiederherstellung und `requestEntrance`-Fallback. `Movement.TweenTo` (genutzt von `AutoFarm.lua`) prüft nun `CanPortalTeleport` vor und während langer Flüge (`remDist > 1400`) und passt Status (`"Portal Teleport -> ..."`) sowie Tween-Restdistanz sauber an.
- **MCP-Live-Verifikation (`qay_1098` @ Sea 3):** Bundle gebaut (`323.637` Zeichen in `Dist/AppleHub.lua`), `_G.AppleHub_Gen = 29` geladen, UI-Labels verifiziert (`Auto Farm Level`, `Boat`, `Boat Speed`, `Boat Fly Height`, `Portal C Gateway Warp`) und `0` Hub-/UI-Fehler.

## 2026-12-06 — Combat & Farm Settings in Config Tab + Global NPC Support
- **`Config.lua` & `ConfigTab.lua`:** `Weapon`, `Fast Attack`, `Bring Mob`, neu `Bring Mob Range` (`50`–`500 st`, Default `260`), `Auto Buso Haki`, `Farm Position` (`Above`/`Behind`/`Below`) und `Farm Distance` aus `AutoFarmTab.lua` in die neue Sektion `Combat & Farm` in `ConfigTab.lua` verschoben und in `SyncOptionsToUI` ergänzt.
- **`Combat.lua`, `AutoFarm.lua` & `Prehistoric.lua`:** Gemeinsame NPC-Farm-Helper (`Combat.ComputeFarmCFrame`, `Combat.BringMobs`, `Combat.PerformFarmAttack`, `Combat.NormalAttack`) implementiert und in `AutoFarm` sowie `Prehistoric` (`killTargetMob` für Hydra/Scrap-Metal-Mobs & `killGolem` für Lava Golems) eingebunden, sodass alle Kampf-/Positionseinstellungen inklusive `Bring Mob Range` überall beim NPC-Farmen greifen.
- **MCP-Live-Verifikation (`qay_1098` @ Sea 3):** Bundle gebaut (`325.877` Zeichen in `Dist/AppleHub.lua`), `_G.AppleHub_Gen = 31` live geprüft (`Combat & Farm`, `Bring Mob Range`, `Weapon`, `Fast Attack`, `Bring Mob`, `Auto Buso Haki`, `Farm Position`, `Farm Distance` alle `1×` vorhanden, `Position & Movement` entfernt), `0` Hub-/UI-Fehler.

## 2026-12-06 — Minimize Hotkey Persistenz (Per-Account & Global Fallback)
- **`Config.lua` & `SettingsTab.lua`:** `Config.SaveMinimizeHotkey` (`AppleHub/minimize_hotkey.json`) ergänzt und in `Config.Set("MinimizeKey", ...)` / `Config.Load()` eingebunden. Änderungen am `Minimize Hotkey` werden sofort sowohl in `AppleHub/<PlayerName>-config.json` als auch global in `AppleHub/minimize_hotkey.json` gespeichert, sodass auch neue Accounts den gespeicherten Minimize Hotkey direkt erben.
- **Build:** Bundle neu gebaut (`327.403` Zeichen in `Dist/AppleHub.lua`); MCP-Client-Verifikation auf `f2f2d22f` lief beim Rückkanal in ein Timeout (Datei über `execute-file` gesendet).

## 2026-12-06 — Get and Upgrade Item Gruppe + Dark Blade V3 Untertab
- **`Init.lua` & `DarkbladeTab.lua`:** Einklappbare Parent-Gruppe `"Get and Upgrade Item"` (`Window:AddGroup`) direkt unter `"Sea Events"` erstellt und `Dark Blade V3` über `parentOrWindow:AddSubTab` als Untertab in `Get and Upgrade Item` eingeordnet.
- **Build:** Bundle neu gebaut (`327.615` Zeichen in `Dist/AppleHub.lua`) und per `execute-file` an `29f32f17` gesendet (`get-data-by-code` / `get-console-output` Timeout).
