# THE PITCH

> *Every idea has a story. Every decision has consequences.*

**THE PITCH** is a narrative-driven indie game prototype built with **Godot 4 (GDScript + native UI)**. Enter a fictional startup and innovation ecosystem, shape a digital waste-management idea, recruit a team (or go solo), submit your application, survive a real judging shortlist, handle team disagreements, pitch on stage, answer tough judge questions (including custom written answers), and discover how your decisions shaped the outcome.

---

## Playable Story: THE SHORTLIST

**Featured Competition:** *Future Cities Innovation Challenge* (fictional)

- **Premise:** Develop a realistic digital waste-management solution for an urban problem.
- **Cast (all fictional):**
  - **Rohan Menon** — Technical Developer (practical, direct, focused on failure modes)
  - **Ananya Rao** — Creative Designer (expressive, human-centered, pushes memorable experiences)
  - **Kabir Sethi** — Business & Marketing Strategist (sharp, pragmatic, focused on adoption & budgets)
  - **Dr. Meera Nair** — Supportive Mentor (Urban Policy Researcher)
  - **Arjun Deshmukh** — Strict Technical Evaluator (Systems Architect)
  - **Sonia Kulkarni** — Sceptical Investor (Impact Fund Partner)

---

## How to Open & Run in Godot 4

1. Install **Godot 4.2+** (Standard Edition, no .NET required) from [godotengine.org](https://godotengine.org/download).
2. Open Godot Engine and click **Import**.
3. Select the `project.godot` file in the root of this repository.
4. Click **Import & Edit**.
5. Press **F5** (or click the **Play** button in the top-right corner) to launch `THE PITCH`.

---

## Controls & Gameplay

- **Mouse / Pointer:** Click buttons, choice cards, navigation tabs, and text fields.
- **Keyboard:** Type your founder name, custom idea details, and custom judge Q&A responses directly into input fields.
- **Dialogue Navigation:** Use **Continue →** to advance or finish typewriter text, and **← Back** to revisit earlier non-branching dialogue beats.
- **Top Bar:** Switch anytime between **Events**, **Profile**, **History**, **Settings**, and **Save**.

---

## Implemented Features

- Complete **17-screen journey**: Main Menu, New Game, Player Profile, Competition Marketplace (5 fictional listings across 5 formats), Competition Details, Intro Story Dialogue, Idea Workshop (3 curated presets + full custom editing), Team Management (Solo or Team with 3 recruitable characters), Application Submission, Shortlisting Verdict (with real pass/reject cutoff & judge notes), Team Preparation & Disagreement Dialogue, Competition Day Backstage, Live 3-Slide Pitch Presentation, 4-Question Judges' Panel Q&A, Final Results (5 distinct endings), Decision History Report, and Settings.
- **Visual-Novel Dialogue Engine:** Portraits, role labels, typewriter speed settings, conditional nodes based on flags/mode/recruited teammates, Next/Back navigation, and consequence feedback.
- **Central Decision & Consequence Engine:** Tracks 8 core variables (`team_trust`, `judge_confidence`, `idea_clarity`, `evidence_quality`, `creativity`, `preparation_quality`, `team_coordination`, `competition_performance`) plus per-character trust and persistent story flags with real trade-offs.
- **Custom Answer Evaluation (Transparent & Deterministic):** Option **E** on every judge question lets players write their own response, evaluated using clear rule-based criteria (evidence, feasibility, urban stakeholder context, honest limits/risks, word count). **No AI model is claimed or used.**
- **Local Save / Load:** JSON save file in `user://the_pitch_save.json` with automatic `.bak` backup and corruption recovery.
- **Procedural 2D Visual Direction:** Deep navy, violet, and warm amber aesthetic with vector-style illustrated backdrops and expressive character portraits — zero copyrighted assets, cleanly replaceable later.

---

## Known Limitations

- **Godot 4.8 headless verification complete:** All 17 screens, dialogue sequences, shortlist pass/rejection, custom answer evaluation, endings, and save/load passed automated testing (**28/28 checks, 0 failures**) in **Godot Engine 4.8-stable**. Full human visual playtesting with a live mouse/keyboard window is still recommended before a public release.
- **Single playable competition:** Only *Future Cities Innovation Challenge* is fully playable. The other 4 marketplace listings are clearly labelled **PREVIEW** entries.
- **Rule-based custom answers:** Free-text judge responses use transparent keyword/structure heuristics rather than live natural-language AI evaluation.
- **Procedural placeholder art:** Backdrops and portraits are drawn using crisp native vector shapes and are designed to be swapped with custom illustrations later.
- **No audio yet:** Sound effects and music beds are planned for a future polish pass.

---

## Future Development Roadmap

- Playable storylines for the other 4 marketplace competitions (Hackathon, Seed Pitch, Business Plan Cup, Social Impact Fellowship).
- Custom hand-illustrated backgrounds and animated character expressions.
- Original ambient soundtrack and subtle UI/stage audio cues.
- Expanded branching dialogue trees reacting to multi-competition reputation.
- Optional export presets for Windows, Linux, macOS, and HTML5/Web.
- Optional opt-in local/cloud judge evaluation mode (kept clearly separate from deterministic mode).
