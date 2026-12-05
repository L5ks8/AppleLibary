---
title: GitHub Hub Benchmark — Ordnerstrukturen & Patterns
tags: [github, benchmark, blox-fruits, architecture]
created: 2026-12-05
---

# GitHub Hub Benchmark — Ordnerstrukturen & Patterns

## 1. Warum echte Script-Hubs modular entwickelt werden, aber als Single-File laufen
Reale Roblox-Executer führen in der Regel ein einzelnes `loadstring(game:HttpGet(...))()` aus und unterstützen kein natives Multi-File-`require()` über GitHub-Ordner hinweg. Deshalb trennen moderne Open-Source-Hubs auf GitHub strikt zwischen **Entwicklungsstruktur** (`src/`) und **Auslieferungsdatei** (`Dist/` bzw. `build/`).

---

## 2. Analysierte Hub-Strukturen auf GitHub

### Pattern A: Multi-Game Hub (`tlredz/Scripts` / Redz-Muster)
- **`main.luau`**: Loader-Entrypoint am Root (wählt Spiel anhand `game.PlaceId`, übergibt optional `Settings`-Tabelle wie `JoinTeam`, `Translator`).
- **`Games/`**: Spielspezifische Feature-Module (z. B. `BloxFruits`).
- **`Library/`**: Eigene UI-Library getrennt von der Game-Logik.
- **`Utils/`**: Gemeinsame Hilfsfunktionen (Tweening, ESP, Remote-Wrapper).
- **`Translator/`**: Sprachdateien.

### Pattern B: Feature-Modularer Hub (`src/` + Bundler)
- **`src/core/`**: Lifecycle, Connections, Konfiguration (`Save`/`Load`), gemeinsamer State.
- **`src/data/`** oder **`src/tables/`**: Sea/Level/Quest-Tabellen und Koordinaten.
- **`src/modules/`**: Isolierte Feature-Engines (`autofarm.lua`, `combat.lua`, `movement.lua`, `esp.lua`, `stats.lua`).
- **`src/ui/` / `src/tabs/`**: Reine UI-Definitionen, getrennt von der Spiellogik.
- **`build/` / `dist/`**: Durch einen Bundler (`bundle.py`, DarkLua o. ä.) zusammengeführt in eine einzelne `loadstring`-fähige `.lua`-Datei.

---

## 3. Entscheidungen für `AppleHub`
1. Wir übernehmen **Pattern B** im Ordner `AppleHub/` (klare Trennung zwischen `Core`, `Data`, `Modules`, `Tabs` und `Build/Bundler`).
2. Die UI-Library bleibt komplett ausgelagert in `Ui Libary/` und wird über deinen Cloudflare Worker (`https://glass-ui.glassui-cdn.workers.dev/lib`) geladen — keine UI-Logik wird im Hub dupliziert.
3. Jede Sea-Quest-Logik wird **dynamisch** aus dem Live-Client (`ReplicatedStorage.Quests` + `GuideModule`) bezogen statt nur aus einer starren Liste, damit auch zukünftige Level-Updates abgedeckt sind.
