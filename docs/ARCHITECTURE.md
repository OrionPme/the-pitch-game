# Technical Architecture — THE PITCH

## Project Layout

```text
game/
├── project.godot                          # Godot 4.2+ config (GL Compatibility)
├── assets/
│   └── icon.svg                           # Original vector game icon
├── scenes/
│   └── main.tscn                          # Root entry scene
├── scripts/
│   ├── main.gd                            # Shell: backdrop, top bar, screen host, transitions, toasts
│   ├── autoload/
│   │   ├── theme_factory.gd               # Palette, StyleBoxFlat builders, global Theme
│   │   ├── game_state.gd                  # Central runtime state & serialization
│   │   ├── decision_engine.gd             # Consequence engine, conditions & custom answer rules
│   │   ├── judging_engine.gd              # Configurable weighted shortlist & final scoring
│   │   ├── save_manager.gd                # Local JSON save/load with backup & recovery
│   │   └── scene_router.gd                # Screen routing, params & back-navigation history
│   ├── data/
│   │   ├── characters_data.gd             # Fictional cast & visual portrait metadata
│   │   ├── competitions_data.gd           # Marketplace listings & idea presets
│   │   └── story_data.gd                  # Dialogue sequences, pitch beats & judge Q&A
│   ├── ui/
│   │   ├── scene_backdrop.gd              # Procedural 2D illustrated backgrounds
│   │   ├── character_portrait.gd          # Procedural stylized vector portraits
│   │   └── dialogue_view.gd               # Reusable visual-novel dialogue engine
│   └── screens/
│       ├── menu_and_profile_screens.gd    # Main Menu, New Game, Profile, Settings
│       ├── marketplace_and_setup_screens.gd # Marketplace, Details, Idea, Team, Submission
│       ├── pitch_and_judge_screens.gd     # Pitch Presentation & Judges' Panel Q&A
│       └── results_and_history_screens.gd # Shortlist Verdict, Final Results, Decision History
└── docs/
    ├── ARCHITECTURE.md
    ├── FEATURES_AND_ROADMAP.md
    └── QA_REPORT.md
```

## Design Principles

1. **Data-Driven Narrative Separation:** All story beats, dialogue conditions, judge questions, rubrics, characters, and competition weights live inside `scripts/data/`, keeping UI screens reusable and easy to extend.
2. **Centralized State & Consequences:** Every choice passes through `DecisionEngine.apply_choice()`, updating stats (clamped `0–100`), per-character trust, flags, and the persistent `decision_history` array.
3. **Transparent Judging:** `JudgingEngine` evaluates criteria using competition-specific weight dictionaries (`shortlist_weights` and `weights`). Shortlisting is gated by an explicit cutoff (`shortlist_threshold: 50`), and final results map to five distinct endings (`grand_winner`, `runner_up`, `honourable_mention`, `pivot_recommended`, `shortlist_rejected`).
4. **Honest Custom-Answer Evaluation:** Free-text responses in `judge_dialogue` run through `DecisionEngine.evaluate_custom_answer()`, which checks word count and four transparent categories (evidence, feasibility, stakeholder context, honest limits) and reports detected/missing areas verbatim. No fake AI claims are ever shown.
5. **Safe Persistence:** `SaveManager` writes `user://the_pitch_save.json` and retains `user://the_pitch_save.bak` for graceful fallback if the primary file is missing or corrupted. Schema versioning (`SAVE_SCHEMA_VERSION = 1`) guards against incompatible saves.

## Core Flow Graph

```text
main_menu
  ├── new_game ──► marketplace ──► competition_details
  │                                     └──► intro_dialogue
  │                                              └──► idea_workshop
  │                                                       └──► team_screen
  │                                                                └──► submission_screen
  │                                                                         └──► shortlist_result
  │                                                                                  ├── [pass] ──► prep_dialogue ──► competition_day ──► pitch_screen ──► judge_dialogue ──► results_screen
  │                                                                                  └── [reject] ─► idea_workshop (revise) OR results_screen
  ├── Continue (SaveManager.load_game)
  └── settings
```

Global navigation bar (visible on all screens except `main_menu`) provides direct access to `marketplace`, `profile`, `decision_history`, `settings`, and manual `Save`.

## Save Schema (`schema_version: 1`)

- `player`: name, role, background, motivation, avatar_color
- `idea`: id, title, problem_statement, solution_summary, target_user, focus_pillar
- `competition`: active_competition_id, participation_mode, recruited_team, submission/shortlist/final flags & results, completed_outcomes
- `progress`: current_screen, last_story_screen, dialogue cursor, seen_sequences, flags
- `decisions`: history array, custom_answers array
- `relationships`: team_trust dictionary (`dev`, `designer`, `strategist`)
- `stats`: 8 core numeric variables (`0–100`)
- `settings`: text_speed, transitions_enabled, show_stat_hints
