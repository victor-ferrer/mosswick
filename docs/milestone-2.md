# Milestone 2: trees and roads

Press R or the **Lay road** button, then hold the left button and drag. X removes roads the same way. Esc puts the tool away. Tiles that can't take a road are skipped, and the panel says why.

## How a road gets on the screen

```
mouse drag
    |  RoadTool works out which tiles you crossed
    v
GameMap.lay_road()      checks the rules, remembers the road
    |  road_changed signal
    v
RoadView                redraws that tile and its four neighbours
```

`RoadTool` never draws, and `RoadView` never decides. If carriers or a saved game change a road later, the picture will still be right.

## Godot ideas used here

**Signals.** A signal is an announcement: `GameMap` says "this road changed" without knowing who listens. `RoadView` connects a function to it. This keeps the rules free of drawing code.

**Y-sorting.** Trees are taller than their tile. With `y_sort_enabled`, things lower on the screen are drawn later, so near trees cover far ones. Villagers will use it to walk behind trees.

**Buttons and shortcuts.** The two buttons live in the `CanvasLayer` and use toggle mode. A `Shortcut` lets a key press the button for you.

**Tool scripts.** The files in `tools` extend `SceneTree`, so Godot can run them without opening the game. They made `art/roads.png` and `art/trees.png`.

## Two small tricks

**Choosing the road picture.** Give each side a number: up 1, right 2, down 4, left 8. Add up the sides that touch another road and you get 0 to 15, one number for each possible shape. That number is the picture's place in `art/roads.png`.

**No gaps when you drag fast.** The mouse reports its position now and then, so a quick drag jumps over tiles. `Grid.line()` fills in the tiles between two reports, always stepping sideways or up and down, because roads don't link diagonally.

## Exercise (optional)

Let the player clear trees.

1. Add `remove_tree(tile)` to `GameMap`, with a `tree_changed` signal.
2. Write a test for it next to the road tests.
3. Make `TreeView` listen and erase the cell.
4. Add a `CLEAR` mode to `RoadTool`, and a button.

You will notice that `RoadTool` is no longer a good name. Deciding what to do about that is part of the exercise.
