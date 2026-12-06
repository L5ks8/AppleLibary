---
title: Performance, Memory Safety & Executor Compatibility
tags: [performance, security, executor, mobile, cleanup]
---

# 03 — Performance, Memory-Safety & Executor-Kompatibilität

Zurück zu [[00_Home]] | Vorherig: [[02_Managers_And_Addons]] | Weiter zu [[01_Build_Phases]]

---

## 1. Frame-Budget & CPU-Disziplin

| Zustand                     | Ziel-Budget auf `RenderStepped` | Maßnahmen                                                                                                                                       |
| :-------------------------- | :------------------------------ | :---------------------------------------------------------------------------------------------------------------------------------------------- |
| **Fenster minimiert**       | **`0.00 ms`**                   | Spring-Scheduler pausiert bei 0 aktiven Springs; 3D Camera Glass ausgeblendet/entfernt; Status-Updater schlafen oder überspringen UI-Mutationen |
| **Fenster offen, Idle**     | **`< 0.15 ms`**                 | Nur Text-Änderungen schreiben (Dirty-Check vor `Paragraph:SetDesc`); `UIGradient` & `UIStroke` statisch, keine Frame-Loops pro Element          |
| **Aktive Animation / Drag** | **`< 0.50 ms`**                 | Ein einziger zentraler Spring-Step; kein `GetDescendants()` im `RenderStepped`                                                                  |

---

## 2. `ScreenGui`-Parenting & Schutz

Reihenfolge beim Mounten des `ScreenGui`:
1. `pcall(gethui)` (bevorzugt — versteckt GUI sauber außerhalb von `PlayerGui`/`CoreGui`)
2. Fallback `game:GetService("CoreGui")`
3. Letzter Fallback `LocalPlayer:FindFirstChildOfClass("PlayerGui")`
- `ResetOnSpawn = false`, `ZIndexBehavior = Enum.ZIndexBehavior.Sibling`, `IgnoreGuiInset = true` (damit Mobile-Pills und Toasts sauber positioniert werden).
- Eindeutiger `DisplayOrder` (Main Window `100`, Overlay/Dropdowns/Modals `200`, Notifications `300`).

---

## 3. Anti-Konflikt-Garantien (Koexistenz mit bestehenden Hubs & MCP)

- Eigener Global-Key `AppleGlassUI_Runtime` — berührt **niemals** `_G.PH_*` (`levi.lua`) oder `_G.DBV3_*` (`auto_darkblade_v3.lua`).
- Eigener Workspace-Config-Ordner `AppleGlassConfigs/` — überschreibt keine fremden Config-Dateien.
- Bei `Unload()` / Hot-Reload werden **nur** eigene `Trove`-Handles aufgeräumt (keine globalen `getconnections`/`getgc`-Sweeps).

---

## 4. Mobile & DPI-Ergonomie

- Automatische Erkennung `UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled`.
- Vergrößerte Touch-Hitboxen auf Mobilgeräten (mindestens `40 px` Row-Höhe).
- `UIScale` optional basierend auf `ViewportSize` (`FitWindowToViewport`), sodass das Fenster auf kleinen Bildschirmen nie überläuft.
