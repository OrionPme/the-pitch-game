# QA Report — THE PITCH (Prototype v0.1)

**Date:** 2026-12-29  
**Environment:** Windows workspace (`c:\Users\VICTUS\game`), **Godot Engine v4.8.stable.official.6b1d9928d**, Python 3.11 static checks.  
**Godot 4 Runtime Status:** **Installed & Verified Headlessly (`EXIT=0`, 28/28 checks passed, 0 failures).**

## 0. Real Godot 4.8 Bugs Caught & Fixed

Running `godot --headless --editor --quit` caught 3 real parse errors which were fixed immediately:

1. `scripts/screens/menu_and_profile_screens.gd:434` — `var captured := opt` failed type inference inside untyped loop; changed to `var captured: String = str(opt)`.
2. `scripts/screens/marketplace_and_setup_screens.gd:434` — `var cap_id := cid` failed type inference inside untyped loop; changed to `var cap_id: String = str(cid)`.
3. `scripts/screens/marketplace_and_setup_screens.gd:580` — `BoxContainer.ALIGNMENT_START` does not exist in Godot 4; changed to `BoxContainer.ALIGNMENT_BEGIN`.

## 0.5 Automated Godot 4.8 End-to-End Smoke Test (PASS)

Executed inside Godot 4.8-stable (`--headless -s smoke_test.gd`):

- **17 / 17** game screens instantiated cleanly with zero parse/runtime errors.
- Brief/weak application triggered real **shortlist rejection** (`score=28`, ending `shortlist_rejected`).
- Strong complete application **passed shortlist** (`score=84`).
- Deterministic custom answer evaluator penalized brief answers (`Too Brief`) and rewarded detailed structured answers (`Strong & Structured`).
- Strong run achieved `grand_winner` ending (`score=84`).
- `SaveManager.save_game()` and `SaveManager.load_game()` round-tripped player state cleanly and cleaned up the test save file.
- **Total:** `28 checks, 0 failures` (`EXIT=0`).

## 1. Automated Static Checks Performed (PASS)

| Check | Result | Details |
| --- | --- | --- |
| GDScript file inventory | PASS | 17 modular `.gd` scripts verified |
| `project.godot` resource paths | PASS | All `res://` scene, icon, and autoload paths exist |
| `scenes/main.tscn` resource paths | PASS | `res://scripts/main.gd` exists |
| `assets/icon.svg` XML validity | PASS | Parsed cleanly with `xml.etree.ElementTree` |
| Balanced delimiters (`()`, `[]`, `{}`) | PASS | **0** errors across all 17 scripts (after stripping strings & comments accurately) |
| Godot 3 legacy syntax scan | PASS | **0** occurrences of `export var`, `onready var`, `yield(`, or `.instance()` |
| `class_name` registry | PASS | All 10 classes registered: `CharacterPortrait`, `CharactersData`, `CompetitionsData`, `DialogueView`, `MarketplaceAndSetupScreens`, `MenuAndProfileScreens`, `PitchAndJudgeScreens`, `ResultsAndHistoryScreens`, `SceneBackdrop`, `StoryData` |
| Navigation route completeness | PASS | All 17 `SceneRouter.navigate_to(...)` targets are handled in `scripts/main.gd` |
| Character / Speaker ID integrity | PASS | Every speaker & judge ID in `StoryData` exists in `CharactersData.CAST` |
| Stat key integrity | PASS | Every stat key in `effects` dictionaries exists in `GameState.DEFAULT_STATS` |

## 2. Static Warnings Noted (Non-Blocking, Verify in Godot 4)

The static checker flagged 3 lines using `:=` with `Dictionary.get()` passed through a typed function return (`String`):

- `scripts/screens/pitch_and_judge_screens.gd:79`
- `scripts/screens/results_and_history_screens.gd:303`
- `scripts/ui/dialogue_view.gd:262`

All three call `DecisionEngine.format_deltas(...)` which explicitly returns `String`, so Godot 4 infers `String` cleanly — still worth confirming during first editor import.

## 3. Manual Test Checklist (To Run in Godot 4)

Once Godot 4.2+ is installed and `project.godot` is imported:

- [ ] Launch game (`F5`) — confirm zero parse/runtime errors in the Godot Output/Debugger panels.
- [ ] Complete **New Game** → **Marketplace** → **Future Cities Details** → **Intro Dialogue**.
- [ ] Test both **preset idea selection** and **custom idea text** in `idea_workshop`.
- [ ] Test **Team mode** (recruit 1–3 teammates) and verify the **team disagreement** scene appears.
- [ ] Test **Solo mode** and verify the solo reflection variant appears instead.
- [ ] Submit a weak/brief application to verify **Shortlist Rejection** triggers properly.
- [ ] Submit a strong application to verify **Shortlist Selected** unlocks Prep → Competition Day → Pitch → Judge Q&A.
- [ ] On **Judge Q&A**, test choices **A–D** AND **Option E (custom text answer)** with both a brief answer and a detailed answer mentioning evidence, cost/pilot, users, and limits.
- [ ] Confirm **Save**, close/reopen the game, and click **Continue** from the Main Menu.
- [ ] Confirm **Decision History** shows all choices, stat deltas, and custom answers.
- [ ] Confirm **Enter Another Competition** resets competition progress while keeping player identity and completed outcomes.
