# QA Report — THE PITCH (v0.2 Cinematic & Layout Repair)

**Date:** 2026-12-29  
**Engine:** `Godot Engine v4.8.stable.official.6b1d9928d`  
**Live Deployment:** https://orionpme.github.io/the-pitch-game/  
**Status:** **All 34 / 34 automated regression & layout checks passed (`EXIT=0`).**

## 1. Root Causes Identified & Fixed (UI / Responsive Layout)

1. **Vertical 1-character wrapping inside `HBoxContainer`:**
   - **Root cause:** `ThemeFactory.make_body()` and `ThemeFactory.make_heading()` enabled `TextServer.AUTOWRAP_WORD_SMART` by default. Inside horizontal containers (notably `_top_bar` in `scripts/main.gd`), Godot assigned those labels a minimum width of 0, causing them to wrap one character per line and expand the header vertically across the viewport.
   - **Fix:** Added `ThemeFactory.make_inline_label()` (`AUTOWRAP_OFF`), added `wrap: bool = true` to `make_heading`/`make_body`, and ensured wrapping labels always set `size_flags_horizontal = Control.SIZE_EXPAND_FILL`.
2. **Unconstrained header / nav buttons & content overlap:**
   - **Root cause:** `_top_bar` lacked explicit compact vertical sizing (`SIZE_SHRINK_BEGIN`), `clip_contents`, and single-line nav button styles; `_screen_host` did not clip overflowing children.
   - **Fix:** Locked `_top_bar` to compact horizontal layout (`custom_minimum_size = Vector2(0, 56)`, `SIZE_SHRINK_BEGIN`, `clip_contents = true`), added `ThemeFactory.apply_nav_button()` (`AUTOWRAP_OFF`, `36px` height, active-tab highlight), added responsive hiding of subtitle (`< 920px`) and player status (`< 1120px`), and set `_screen_host` to `SIZE_EXPAND_FILL` + `clip_contents = true`.
3. **Compile-time `Tween` type inference fix:**
   - `ThemeFactory.animate_entrance()` now takes `Control` explicitly and avoids fighting `BoxContainer` child positioning.

## 2. Cinematic Visual-Novel Upgrades

- **Animated Character Portraits (`character_portrait.gd`):** Natural blinking, breathing/idle motion, head sway, 10 expressions (`neutral`, `warm`, `happy`, `confident`, `serious`, `sceptical`, `disagree`, `confused`, `surprised`, `disappointed`), fade entrances, and Tween reactions during dialogue & judge Q&A.
- **Layered Animated Backdrops (`scene_backdrop.gd`):** 8 venues (`menu`, `workspace`, `incubator`, `hackathon`, `team_meeting`, `auditorium`, `judges_panel`, `results`) with floating dust motes, workspace window rain streaks, moving spotlights, screen glow pulses, and subtle pointer parallax.
- **Dialogue & UI Polish (`dialogue_view.gd`, `theme_factory.gd`):** Smooth panel entrances, staggered choice reveals, speaker reaction moods, Reveal button during typewriter text, button hover/press feedback, and animated Shortlist/Results reveals.
- **Audio & Accessibility (`audio_manager.gd`, `settings`):** Original procedural UI/dialogue sound cues (no copyrighted assets) with mute toggle, volume slider, and **Reduced Motion** toggle.

## 3. Automated Verification Results (`Godot 4.8-stable`)

- **Headless clean boot (`--quit-after 5`):** `BOOT_EXIT=0`, **0 errors**.
- **Automated Regression & Layout Suite:** **34 / 34 passed, 0 failures (`TEST_EXIT=0`)**:
  - All 17 screens instantiate cleanly.
  - Shortlist rejection (`score=28`, `shortlist_rejected`) & pass (`score=84`).
  - Deterministic custom answer evaluator (`Too Brief` vs `Strong & Structured`).
  - Grand winner ending (`score=84`).
  - `SaveManager` save/load round-trip & cleanup.
  - Top header compact horizontal height verified: **`56.0px`**.
  - Main content host starts cleanly below header: **`host.y = 56.0`**.
  - Brand subtitle disables vertical autowrap.
  - All nav buttons verified horizontal, single-line, compact.
  - `AudioManager` autoload active.
  - `CharacterPortrait` reaction mood transition verified.
