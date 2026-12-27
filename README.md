# Mosswick

A peaceful village economy game set in a forest, built with Godot 4.8 as a learning project.
You lay roads, place buildings, and watch carriers keep the village supplied.

Mosswick is an original game. Its name, art, maps, sounds and balance are its own.

**Play:** https://victor-ferrer.github.io/mosswick/ (desktop browser, once milestone 0 is merged and published)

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
| `src/title` | The title screen |
| `tests` | Automated tests |
| `docs` | Notes on each milestone |
