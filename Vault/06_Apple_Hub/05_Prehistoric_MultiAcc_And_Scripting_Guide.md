---
title: Prehistoric Island, Multi-Acc & Blox Fruits Scripting Guide
tags: [apple-hub, blox-fruits, prehistoric, multi-acc, gacha, webhook, scripting-guide]
created: 2026-12-06
---

# 05 — Prehistoric Island, Multi-Acc & Scripting Best Practices

Zurück zu [[00_Hub_Home]] | Vorherig: [[04_Hub_Changelog_And_Notes]] | Haupt-Vault: [[00_Home]]

Dieses Dokument hält alle Erkenntnisse aus der Entwicklung und Live-Verifikation von `prehistoric_island.lua` (Accounts `qay_1098` & `Senor_Beast` / `Jdjdjdjduwbdb`) sowie den bewährten Workflow fest, mit dem neue Blox-Fruits-Module sicher, stabil und fehlerfrei gescriptet werden.

---

## 1. Wie man am besten neue Scripts / Module erstellt (Workflow)

1. **Nie raten — zuerst mit `roblox-mcp` live im Client nachsehen:**
   - **Workspace & Objekte prüfen:** Mit `get-data-by-code` exakte Namen, `ClassName`, `Material`, `Color`, `Size`, `CanTouch`, `TouchTransmitter`, `ProximityPrompt` und `ParticleEmitter.Enabled` inspizieren, bevor Filter geschrieben werden.
   - **Aktuelle Remotes & UIs verifizieren:** Über `ReplicatedStorage.Modules.Net`, `script-grep` und gezieltes `decompile` auf Client-Controller (`GachaClient`, `CutGroup`, `UIController.TreeBreak`, `DialogueList`) die tatsächlich aktiven Remotes prüfen — Blox Fruits ersetzt ältere Remotes (z. B. `RF/GachaNetworkRF` statt `CommF_("Cousin", "Buy")`).
2. **Sauberes Hot-Reload- & Lifecycle-Fundament:**
   - Zu Script-Beginn altes Cleanup per `_G.PH_<Modul>_Cleanup()` aufrufen und `myGen = (_G.PH_<Modul>_Gen or 0) + 1` hochzählen.
   - Jede Schleife und jeder Event-Handler prüft `Alive()` (`_G.PH_<Modul>_Gen == myGen`) und registriert Connections in `TrackConn(conn)`.
   - Öffentlichen Inspektions-Hook `_G.PH_<Modul>_GetState()` bereitstellen, um State, Cooldowns, Counts und Phase direkt per MCP verifizieren zu können.
3. **Config-Persistenz & State-Trennung:**
   - Nutzereinstellungen (`State`) getrennt von flüchtigem Laufzeitstatus (`Runtime`), gespeichert als per-UserId-JSON (`PH_<Script>_<UserId>.json`) inkl. Typprüfung & Clamping beim `LoadConfig()`.
   - Objekt-Cooldowns (z. B. übersprungene Bäume oder unaufnehmbare Belohnungen) in Weak-Tables (`setmetatable({}, { __mode = "k" })`) oder zeitbegrenzten Tabellen halten, damit keine Memory Leaks entstehen.
4. **Physik, Tweening & Streaming:**
   - Zwischen Tweens mit `SetHover` (`BodyVelocity` mit `Velocity = Vector3.zero` + aufrechter `CFrame`) stabilisieren, damit der Charakter bei kurzen Pausen nicht abstürzt.
   - Vor Fernzielen auf nicht gestreamten Inseln (`StreamingEnabled`) immer `LocalPlayer:RequestStreamAroundAsync(pos, 3)` aufrufen.
   - Jeder `TweenTo(...)` braucht eine sinnvolle `abortFn`, damit beim Spawnen eines Ziels (z. B. `Lava Golem`, Egg, Bone, Ember) sofort abgebrochen und umgeschaltet wird.
5. **AppleGlassUI Einbindung:**
   - CDN: `loadstring(game:HttpGet("https://glass-ui.glassui-cdn.workers.dev/lib"))()`
   - Immer `ToggleKey = Enum.KeyCode.F15` setzen und Minimize über `AddKeybind` regeln (siehe [[03_BloxFruits_AutoFarm_Mechanics]]).
   - Live-Statustexte in `Paragraph:SetDesc(...)` nur bei geändertem String (`text ~= lastText`) aktualisieren.
   - Nach jedem Edit über `execute-file` + `_G.*_GetState()` + `get-console-output` auf **0 Script-Fehler** prüfen.

---

## 2. Verifizierte Prehistoric-Island-Mechaniken (Sea 3)

### A) Start, Boots-Logik & Multi-Account Sync
- **Magnet- & Inventar-Check vorab (`InvDataConfirmed`):**
  - Zuerst über `RF/GetCraftPlayerData` (und Fallback `CommF_:InvokeServer("getInventory")`) sowie `RF/Craft` (`"PossibleHardcode"`, `"Check"`) den tatsächlichen Stand (`Volcanic Magnet`, `Blaze Ember`, `Scrap Metal`, `YellowBeltUnlocked`) bestätigen, bevor das Script zu Mansion/Hydra fliegt.
- **Boot-Spawn-Regel (`PatrolZone6ForIsland` & `BuyOwnBoat`):**
  - Liegt das eigene Boot (`GetOwnBoat()`) weiter als **`500` Studs** vom Tiki Outpost Boat Dealer (`SEA3_TIKI_BOAT_DEALER_CF`) entfernt und der Charakter sitzt nicht darin (und ist nicht direkt daneben in Zone 6 bei einem Sea Event), wird das alte Boot in `Runtime.AbandonedBoats` markiert und ein neues Boot direkt am Tiki Outpost gespawnt.
- **Multi-Account Koordination (`PH_Prehist_Multi_<JobId>_<UserId>.json`):**
  - Jeder Account schreibt seinen Status (`uid`, `name`, `enabled`, `multiEnabled`, `role`, `leaderName`, `readyToSail`, `boatPos`, `seatBoatOwnerUid`, `serverTime`) in eine eigene JSON-Datei (kein Race Condition durch gemeinsames Schreiben).
  - **Leader** wartet über `WaitForMultiFollowersAtBoat` am Tiki-Boot auf bereite Teammates; **Follower** erkennt das Leader-Boot (`FindPlayerBoat`), setzt sich über `FindPassengerSeat` + `Seat:Sit` auf einen freien Passagierplatz (mit `SkippedSeats`-Cooldown bei Fehlversuch oder Hover-Escort bei vollem Boot).
  - Spielerauswahl über durchsuchbares Multi-Select-Dropdown (`pre.multi_accounts`, live synchronisiert mit `Players`).

### B) Insel-Erkennung, Vulkan-Steine, Lava Golems & Auto Remove Lava

```mermaid
flowchart TD
    Spawn["Prehistoric Island erkannt"] --> RemoveLava["Auto Remove Lava (10 TouchInterests)"]
    RemoveLava --> Start["Direktflug zu Core.ActivationPrompt"]
    Start --> Loop{"Event läuft?"}
    Loop -->|Golem lebt| Golem["Direktflug zum Lava Golem (Y + 7) & Kill"]
    Loop -->|Kein Golem & aktiver Stein| Rock["Direktflug ~5 Studs zum VolcanoRock & Zerstören"]
    Rock -->|Golem spawnt| Golem
    Loop -->|Kein Golem & kein Stein| Relic["FlyToRelicAndWait am PrehistoricRelic"]
    Loop -->|Event fertig >= 45s & >= 4s aus| WaitLoot["10s Nachlauf: alle Eggs & Bones sammeln"]
    WaitLoot -->|Alle eingesammelt| Webhook["Webhook Summary senden"]
    Webhook --> Reset["Auto Reset (falls aktiviert)"]
```

1. **Glühende VolcanoRocks vs. abgekühlte Steine (`IsVolcanoRockActive`):**
   - **Kritische Live-Falle:** Zerstörte/abgekühlte Steine in `PrehistoricIsland.Core.VolcanoRocks` behalten `Material = Enum.Material.Neon` (orange `RGB ~ 0.73 / 0.38 / 0.27`), obwohl die Partikel (`VFXLayer.Specs` & `VFXLayer.At0.Glow`) bereits `Enabled = false` sind.
   - **Regel:** Besitzt ein Stein VFX-Emitter (`Specs`, `Glow`, etc.), darf er **nur** als aktiv gelten, wenn mindestens ein Emitter `Enabled == true` ist — niemals allein wegen `Material.Neon`.
2. **Direkter Anflug & Kampf gegen Lava Golems:**
   - **Kritische Live-Falle:** `PrehistoricRelic` liegt ca. auf `Y ≈ 82`, während `Lava Golem` (`workspace.Enemies["Lava Golem"]`) tiefer um `Y ≈ 59` steht. Ein globales `lavaSafeY` (`relicY + 14`) drückt die Kampfposition `37+` Studs über den Golem — komplett außerhalb der `RE/RegisterHit`-Reichweite!
   - **Lösung:** Direkter `TweenTo` auf `curRoot.Position + Vector3.new(0, 7, 0)` (dynamisches Ziel-Tracking). Sobald ein Lava Golem spawnt, bricht `PatchVolcanoCrack` sofort ab; erst wenn alle Golems und aktiven Steine erledigt sind, fliegt der Charakter per `FlyToRelicAndWait` zum `PrehistoricRelic`.
3. **Auto Remove Lava (`RemovePrehistoricLava`):**
   - **Live verifizierte Lava-Hazards auf `PrehistoricIsland` (`10` `TouchInterest`s):**
     - `Core.InteriorLava` (`Top` + 3× `Lava`)
     - `PrehistoricIsland.Lava` (4×)
     - `Model.Model.Lava` (2×)
   - **Wichtige Ausnahme:** Terrain-Meshes auf der Insel heißen teilweise `Meshes/lavacastle_Cylinder.096` oder `Meshes/fixedvolcano_Plane`. Daher **niemals** pauschal auf Substring `"lava"` löschen, sondern nur:
     1. Alles innerhalb `Core.InteriorLava` / `Core.Lava` (nachdem `GetVolcanoCraterZone` die Kratermaße gecacht hat),
     2. Exakte Hazard-Namen (`lava`, `lavapool`, `magmapool`, `killbrick`, `burn`),
     3. Nicht-Prompt-`BasePart`s mit `TouchTransmitter` (außerhalb `VolcanoRocks`, `PrehistoricRelic`, `SpawnedDragonEggs`, `Bone`, `Chest`).
4. **Sicheres Einsammeln & Schutz vor vorzeitigem Auto-Reset:**
   - Beim Event-Start können `HideLabels` oder kurze HUD-Lücken feuern. Darum wird `Runtime.IslandStartedAt` gespeichert; ein Abschluss wird erst akzeptiert, wenn `eventElapsed >= 45s`, der Event-Status `>= 4s` durchgehend aus ist (`Runtime.IslandEventLostAt`), `0` Lava Golems und `0` aktive Steine vorliegen und danach noch eine `10s`-Nachlaufzeit nach Event-Ende bzw. letztem Egg/Bone-Pickup abgelaufen ist (`#remainingEggs == 0 and #remainingBones == 0`).
   - `RE/CollectedDragonEgg` setzt nur `Runtime.LastRewardCollectedAt` statt sofort `IslandCompletedFlag = true`, damit übrige Bones/Eggs noch mitgenommen werden.
   - Bones werden auch in `workspace._WorldOrigin` gesucht; nicht aufnehmbare Objekte (z. B. bei vollem 99er Egg-Cap) werden nach `3` Fehlversuchen über `Runtime.RewardFailCount` übersprungen.

---

## 3. Soul Guitar M1 (Bäume & Vulkan-Steine)

- **Auto-Equip (`EnsureSoulGuitarTool`):** Prüft Character & Backpack; falls Soul Guitar dort fehlt, lädt es `getInventoryWeapons` über `CommF_:InvokeServer("LoadItem", toolName)`.
- **Exklusiv-Modus (`UseSelectedSkills`):** Wenn `"Soul Guitar M1"` in `VolcanicSkills` oder `TreeSkills` aktiviert und Soul Guitar vorhanden ist, schießt das Script **ausschließlich** `Soul Guitar M1` (`0.36s` Cooldown) und wechselt niemals auf andere ausgewählte Skills.
- **Kleine Bäume vs. große Bäume (`GetBreakableTreeTrunk` & `FindNearbyHydraTree`):**
  - Die kleinen runden Büsche/Bäume direkt um den Dojo-Innenhof (`DRAGON_DOJO_CENTER`, `Meshes/tree_Cube` `1.7×6.2×1.7` + `Meshes/plant1_Icosphere`) tragen keinen `CuttableObject`-Tag (Priorität 1 mit kurzer `3.2s`-Prüfung und `SkippedTrees`-Cooldown auf Stamm-Parts).
  - Bei `CuttableObject`-Bäumen werden große `48.3`-Stud-`Basalt`-Klippenbäume, `55–102`-Stud-Großbäume (`GetBoundingBox().Y > 34` / `Size.Y >= 26`) sowie unzerstörbare `jungleoptimization_mansion`/`fixedprops_proptest`-Meshes konsequent herausgefiltert.

---

## 4. Fruits (Auto Roll, Auto Store & Auto Close UI) & Discord Webhook

- **Zioles Fruit Gacha (`TryRollRandomFruit`):**
  - Remote: `ReplicatedStorage.Modules.Net["RF/GachaNetworkRF"]`
  - Check: `rfGacha:InvokeServer({ Context = "Check", BoxName = "ZiolesGacha", SpokeNPC = "Blox Fruit Gacha" })` → liefert `RequirementsMet`, `Level`, `Price`, `PaidRandomItemsRestricted` und `Cooldown.TimeEnds` (`os.time()`-Timestamp für präzises Warten ohne Spam).
  - Roll: `rfGacha:InvokeServer({ Context = "Purchase", BoxName = "ZiolesGacha" })`.
- **Auto Store Fruits (`FindStorableFruitTools` & `StorePhysicalFruits`):**
  - Physische Fruits im Backpack/Character lassen sich eindeutig an `tool:FindFirstChild("EatRemote", true) ~= nil` erkennen (equipped Fruit-Fähigkeiten wie `Portal-Portal` haben kein `EatRemote`).
  - Einlagern über `CommF_:InvokeServer("StoreFruit", OriginalName, tool)` (mit automatischem Kurz-Equip & Restore auf das vorherige Tool, falls der Server Halten verlangt). Rückgabewert `number` markiert vollen Storage-Cap (`FruitStorageFullUntil`).
- **Auto Close Fruit/Gacha UI (`CloseGachaRewardPopup`):**
  - Das Reveal-Fenster mit dem roten `X`-Button ist `PlayerGui.ModelPopup` (`CloseButtonFrame.CloseButton` via `Activated`-Signal).
  - Listener auf `ModelPopup:GetPropertyChangedSignal("Enabled")` + Fallback auf Spinner/Gacha ScreenGuis + `GachaWindow:Close(true)` schließen das Fenster automatisch in wenigen Millisekunden.
- **Discord Webhook (`WebhookTab` & `SendDiscordWebhookSync`):**
  - Nutzt Executor-HTTP (`request` / `http_request` / `http.request` / `syn.request`), sendet asynchron im `task.spawn` (und synchron vor Auto-Reset) Discord-Embeds mit optionalem `<@UserId>`/`@everyone`-Ping und Server-JobId für Island Found, Event Start, Event Complete, Eggs/Bones, Magnet Craft sowie Fruit Roll/Store.
