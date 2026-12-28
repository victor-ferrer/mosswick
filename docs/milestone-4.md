# Milestone 4: buildings

Press 1, 2 or 3 (or use the buttons) to pick the Storehouse, Farm or Mill. A see-through picture follows the mouse: green if it fits, red if not, and the panel says why. Point at the tile where the road should start and click. Esc puts the building back.

| Building | Ground | Door, counted from the left |
|---|---|---|
| Storehouse | 3x2 | Middle |
| Farm | 3x3 | First tile |
| Mill | 2x2 | First tile |

## The rules for placing

- Every tile must be free: no water, rock, tree, road or other building.
- The tile in front of the door must be walkable. A road there is fine.
- A building may not cover the tile in front of another door.
- Nobody may be standing there.

The first three are about the land, so `GameMap` checks them. The last is about people, so `World` checks it. If a villager planned to walk through the new building, `World` finds them another way.

## Godot ideas used here

**Drawing by hand with `_draw()`.** The see-through picture isn't a node. `BuildingTool` draws a rectangle, a texture and a triangle itself, every frame while a building is in hand.

**Making nodes from code.** `BuildingView` creates a `Sprite2D` for each building and adds it with `add_child()`. Until now, every node was already in a scene file.

**Resources are counted.** Godot keeps a texture in memory only while something refers to it. The first version of the preview loaded its picture inside `_draw()` and kept no reference, so the picture was gone before it reached the screen and a plain block appeared instead. The `TEXTURES` constant holds on to them.

**Order of input.** When you click with a building in hand, `BuildingTool` gets the click first and calls `set_input_as_handled()`. Without that, the same click would also send the villager.

## One small trick

The mouse holds the door, not the corner of the building. You think "the road comes in here", so that is the point you choose, and `Building.top_left_for()` works out the rest.

## Exercise (optional)

Let the player remove a building. (Milestone 6.5 adds this to the game. Try it yourself first, then compare.)

1. Add `remove_building(building)` and a `building_removed` signal to `GameMap`.
2. Test that its tiles are walkable and buildable again.
3. `BuildingView` must remove the right sprite. How will it know which one that is?
4. The pathfinder has to look at the ground again, and so does the road at the door.
