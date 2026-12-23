# Algorithmia

A 2D puzzle-platformer built in **Godot 4** that teaches the three core building blocks of algorithmic thinking — **if-else**, **loop**, and **function** — by turning each one into a physical puzzle the player solves inside the game world.

Algorithmia is the artifact of an undergraduate thesis (*skripsi*):
**"Pengembangan Game Platformer Puzzle untuk Mendukung Pembelajaran Algoritma."**
The research follows a Design Science Research (DSR / Jalur A) approach — the contribution is the designed game and its design principles, not a causal claim about motivation.

---

## Concept

The player controls a character through a series of levels. Platforming (walk, jump, climb, bounce) is only the **wrapper** that moves the player between puzzles — it is deliberately *not* the pedagogical part. The actual learning happens at **terminals**: interact with one and a code panel opens showing a short Python-style snippet with blanks. The player fills the blanks by picking options, runs the code, and the **world itself reacts** to what they wrote — a gate opens, a platform rotates, a bridge extends. The level is solved only when the chosen code produces the right effect.

This "the code changes the world" design is the thesis's intrinsic-integration idea: the concept being taught is the same thing that lets you progress, rather than a quiz bolted onto a game.

---

## Learning structure

10 levels, grouped by concept on the level-select screen. Levels unlock sequentially — you must clear the previous one to open the next.

| Group | Levels | Concept |
|-------|--------|---------|
| If-Else | 1 – 3 | Conditions, `if`/`else`, boolean logic, `and` |
| Loop | 4 – 6 | Counted repetition and `while` loops with a stop condition |
| Function | 7 – 9 | Calling functions, arguments, and parameters |
| Combined | 10 | An integration level (internal stages 10a/10b/10c) that mixes all three concepts |

Difficulty increases in **conceptual depth**, not platformer reflex difficulty.

---

## Controls

| Action | Key | Controller |
|--------|-----|-----------|
| Move left / right | `A` / `D` or `←` / `→` | D-pad / left stick |
| Jump / climb | `Space` | — |
| Interact with terminal | `F` | — |

---

## Project structure

```
algorithmia/
├── project.godot          # Godot 4.6 project (Forward+ renderer, D3D12 on Windows)
├── export_presets.cfg      # Windows desktop export preset
├── assets/                 # sprites, audio, fonts
├── scenes/
│   ├── title_screen.tscn   # title / main menu
│   ├── levels.tscn         # concept + level select
│   ├── levels/             # level_1 … level_10
│   ├── player.tscn         # player character
│   ├── logic_panel.tscn    # fill-the-blank code panel (core mechanic)
│   ├── terminal.tscn       # interactable that opens the code panel
│   ├── encyclopedia.tscn   # in-game reference for the concepts
│   ├── tutorial.tscn       # first-run tutorial
│   ├── hud.tscn, pause_menu.tscn, settings.tscn
│   └── victory_screen.tscn, defeat_screen.tscn
└── scripts/
    ├── player.gd           # movement, jump, ladder climb, trampoline bounce
    ├── logic_panel.gd      # builds the code template + blank choices, emits the run result
    ├── rule_evaluator.gd    # translates chosen code into world effects per level
    ├── terminal.gd         # interact prompt + opens the panel
    ├── level_1.gd … level_10.gd   # per-level puzzle logic
    ├── encyclopedia.gd, tutorial.gd, levels.gd
    └── user_config.gd, music_manager.gd, sfx_manager.gd, scene_transition.gd
```

### Autoloads (singletons)
- **UserConfig** — saves settings, level progress, and research data to `user://user_config.json`
- **MusicManager** — background music per screen
- **SfxManager** — sound effects
- **SceneTransition** — fade transitions between scenes

---

## Core mechanic: the logic panel

`logic_panel.gd` renders a code template with syntax highlighting and one or more blanks. Each blank is filled from a set of options (optionally "unique" so an option can only be used once). Once every blank is filled the player hits **Run**, and the panel emits the chosen values. Each level's script passes those choices to `rule_evaluator.gd`, which maps them to an outcome — and the level's objects respond accordingly. There is no hidden "correct answer" check on most levels: the world simulates the player's code and success follows from the result.

---

## Research instrumentation

Because the build doubled as the research artifact, two things are tracked quietly via `UserConfig`:
- a random **UID** generated once on first run (used to link a player's session to their questionnaire response)
- total **play time**, saved periodically

Motivation was measured with the **IMMS** (Keller's ARCS model) in a pretest/posttest design. Study details live in the thesis document, not here.

---

## Running the project

1. Install **Godot 4.6** (standard / GDScript build).
2. Open `algorithmia/project.godot` in the Godot editor.
3. Press **Play** (F5), or run an exported Windows build via the preset in `export_presets.cfg`.

Progress and settings persist in the Godot `user://` data folder; delete `user_config.json` there to reset.

---

## Built with

Godot 4.6 · GDScript · Forward+ renderer · Aseprite
