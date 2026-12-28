# Clean-up between milestones 6 and 7

Before adding builders, we compared the code with Godot's own guidelines and fixed what didn't match. The game plays exactly as before. That is what **refactoring** means: changing how code is written without changing what it does.

## 1. Tests you can trust

**A crashed test looked like a passed one.** When a script hits an error, Godot prints a message and leaves the function. The test runner only counted wrong answers, so a test that crashed after its first check was reported as "ok".

The runner now listens to Godot's error messages with a `Logger`, and any error fails the test. To be sure it stays that way, `tests/must_fail` holds four tests that are broken on purpose. GitHub runs them on every change, and stops if they *don't* fail.

**The game screen had no tests.** The rules were well covered, but both bugs in the task list were in the interface. `tests/test_game_screen.gd` now opens the real game, moves a pretend mouse, clicks and presses keys.

To check the new tests, we put both old bugs back for a moment. Each one was caught. A test you have never seen fail hasn't proved anything yet.

## 2. Names and data that Godot understands

**Classes with names.** Scripts used to begin with a list of `preload` lines, one for each script they needed: 93 in total. Now each script gives itself a name:

```gdscript
class_name Carrier
extends Villager
```

`Carrier` is then known everywhere, in every script and in the editor.

**Data in files, not in code.** Buildings used to be entries in a dictionary inside `building.gd`. A typing mistake there only showed up when the game ran into it. Each building is now a file in `data/buildings`, made from the `BuildingType` class:

- Open one in Godot, and the Inspector shows its size, door, work and stock as fields you can edit.
- Each field has a type, so a wrong name is an error before the game starts.

`Catalog` lists them all by name. This kind of object, which Godot can save and load, is a **Resource**.

**`null` instead of -1.** "Carrying nothing" used to be a special number. Now items are objects, and nothing is simply `null`.

**A strict setting.** `project.godot` now treats a variable without a type as an error. Nobody has to remember the rule, because the tests stop if it is broken.

## 3. A smaller game screen

**One job per script.** `game.gd` had grown to 230 lines and did everything the player sees. It now only connects the parts. The panel, the toolbar and the short messages look after themselves, in `src/ui`. The toolbar makes a button for every building in the `Catalog`, so a new building needs no new button.

**Rules that don't talk.** The rules used to answer with sentences such as "A tree is in the way". Now they answer with a fact, an `Obstacle` of kind `TREE`, and `Messages` turns it into words. If the game is ever translated, most of the work is in that one file. A test checks that every fact has its words.

**Actions instead of keys.** The code used to ask "is D pressed?". Now it asks for the action `move_right`, and the Input Map in the project settings says which keys do that. Change a key there, and the label on the button follows.

## What we left alone

- **Our own clock** instead of `_physics_process`. The tests can run a thousand ticks at once without opening the game.
- **Maps in JSON** instead of Godot resources. They are easy to read, compare and edit by hand.
- **Buildings and carriers partly assembled in code**, and **no shared theme** for the interface. Both would be nice, and neither is in the way yet.

## Exercise (optional)

Add a key that centres the camera on the villager.

1. Create the action in the project settings, under Input Map.
2. Decide which script should listen for it. Who knows both the camera and the villager?
3. Write the test first, in `test_game_screen.gd`, and watch it fail.
