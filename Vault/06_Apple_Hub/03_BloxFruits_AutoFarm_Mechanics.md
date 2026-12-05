---
title: Blox Fruits Auto-Farm & Live-Client Mechaniken
tags: [blox-fruits, autofarm, quests, combat, net-remotes]
created: 2026-12-05
---

# Blox Fruits Auto-Farm & Live-Client Mechaniken

Alle folgenden Fakten wurden direkt am Live-Client (`abudiaj`, Sea 1, `PlaceId = 2753915549`, Level `211`) verifiziert.

---

## 1. Dynamische Quest-Auflösung (Sea 1 / Sea 2 / Sea 3)

Statt fester Quest-Tabellen pro Update nutzt `src/Data/Quests.lua` zwei offizielle Game-Module in `ReplicatedStorage`:
- **`ReplicatedStorage.Quests`** (`51` Quest-Gruppen): Enthält `LevelReq`, `Name` und `Task = { [MobName] = Count }`.
- **`ReplicatedStorage.GuideModule.Data.NPCList`** (`17` aktive NPCs in Sea 1): Key ist direkt das `HumanoidRootPart` (`Instance`) des Quest-NPCs in der aktuellen Sea, Value enthält `NPCName`, `Levels` und `InternalQuestName`.

### Wichtige Filter-Regeln (Live beobachtet)
1. **Boss-Quests herausfiltern:** Einträge mit `RequiredCount <= 1` (z. B. `The Gorilla King`, `Yeti`, `Mob Boss`, `Warden`) dürfen beim Level-Farmen nicht bevorzugt werden, weil Bosse lange Respawn-Zeiten haben.
2. **Team-Startquest (`Pirates` vs. `Marines`):** Bei Level `< 10` gibt es sowohl `BanditQuest1` (Pirates) als auch `MarineQuest` (Marines). Über `LocalPlayer.Team.Name` wird die passende Starter-Quest gewählt.
3. **Sonderquests ausschließen:** Gruppen wie `BartiloQuest`, `CitizenQuest`, `Trainees` werden übersprungen.
4. **EnemySpawns & Name-Matching:** `workspace._WorldOrigin.EnemySpawns` enthält Spawns mit Suffix (z. B. `"Sky Bandit [Lv. 150]"`). Durch Entfernen von `%s*%[Lv%.%s*%d+%]$` stimmt der Name exakt mit `MobName` aus `Quests` überein. Bei verlassenen Inseln (`StreamingEnabled`) lädt `LocalPlayer:RequestStreamAroundAsync(pos, 3)` NPCs und Spawns nach.
5. **Quest-Annahme:** `ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", quest.Group, quest.Index)` (Abbruch bei veralteter Quest über `"AbandonQuest"`).

---

## 2. Combat, Buso & Fast Attack (2026 Net Pipeline)

- **Weapon Equip (`Combat.EquipWeapon`):** Tools tragen in Blox Fruits `tool:GetAttribute("WeaponType")` und `tool.ToolTip` (z. B. `"Melee"`, `"Sword"`, `"Blox Fruit"`, `"Gun"`). Gesucht wird zuerst in `Character`, danach im `Backpack`, ausgerüstet über `Humanoid:EquipTool(tool)`.
- **Auto Buso Haki (`Combat.EnsureBuso`):** Prüft `Character:FindFirstChild("HasBuso")` und ruft bei Bedarf rate-limitiert `CommF_:InvokeServer("Buso")` auf.
- **Fast Attack (`Combat.FastAttack`):**
  - Remotes in `ReplicatedStorage.Modules.Net`: `RE/RegisterAttack`, `RE/RegisterHit`, `seed`.
  - Zusätzlich wird ein eventueller verschleierter `RemoteEvent` mit `Id`-Attribut aus `Util`/`Common`/`Remotes`/`Assets`/`FX` gecaptured (`bit32.bxor` Payload mit `seed`).
  - Trifft alle lebenden Mobs in `workspace.Enemies` im Umkreis (`~80` Studs). Für `Blox Fruit` / `Gun` greift ergänzend Tool `:Activate()`.

---

## 3. Wichtige AppleGlassUI-Falle (`ToggleKey`)

> [!CAUTION]
> Niemals `ToggleKey = Enum.KeyCode.Unknown` an `GlassUI:CreateWindow` übergeben! In Roblox haben Mausklicks `input.KeyCode == Enum.KeyCode.Unknown` — das Fenster würde sich sonst bei jedem Klick selbst minimieren.
> Lösung: Im Hub wird `ToggleKey = Enum.KeyCode.F15` übergeben und der eigentliche Minimize-Hotkey ausschließlich über das Keybind-Element (`settings.minimize_key` in `SettingsTab.lua`) verwaltet.
