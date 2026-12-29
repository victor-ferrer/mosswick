# Mosswick

A peaceful village economy game set in a forest, built with Godot 4.8 as a learning project.
You lay roads, place buildings, and watch carriers keep the village supplied.

Mosswick is an original game. Its name, art, maps, sounds and balance are its own.

**Play:** https://victor-ferrer.github.io/mosswick/ (desktop browser)

**Learn:** https://victor-ferrer.github.io/mosswick/learn/ shows how it was made, step by step

## Licence

The code is under the [MIT licence](LICENSE).

## Working on it

1. Install [Godot 4.8](https://godotengine.org/download) (the standard version, not .NET).
2. Open `project.godot` in Godot and press F5 to run the game.

Run the tests from this folder. The first command is only needed after a fresh clone:

```sh
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```

Every push to `main` runs the tests, builds the web version and publishes it.

| Folder | Holds |
|---|---|
| `src/sim` | Game rules. No nodes, no drawing |
| `data` | Items, terrains and buildings. Open one in Godot to change it in the Inspector |
| `src/view` | Drawing, camera and tile picking |
| `src/game` | The game screen and its tools, which join rules and view |
| `src/ui` | Panels, buttons and everything the game says to the player |
| `src/settings` | What the player can adjust, and the screen for it |
| `src/title` | The title screen |
| `maps` | Map files |
| `art` | Images. All placeholders, made by scripts in `tools` |
| `tools` | Scripts used while developing |
| `tests` | Automated tests |
| `docs` | Notes on each milestone |
| `learn` | The learning guide, a web page published next to the game |
