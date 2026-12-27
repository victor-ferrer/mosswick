# Milestone 3: walkers

A villager waits in the middle of the clearing. Click a tile to send them there. Dots show the way and a ring marks the end. Click again at any time to change your mind. If the villager can't go, a message says so. Put the road tool away first (Esc), because it uses the same button.

## How a click becomes a walk

```
click -> game.gd -> World.send(villager, tile)
                        |  Pathfinder finds the tiles to cross
                        v
                    Villager.follow(path)

10 times a second:  World.tick() -> Villager.tick()
every frame:        VillagerView asks where the villager is, and draws it
```

## Pathfinding

`Pathfinder` is a thin wrapper around `AStarGrid2D`, which comes with Godot. We tell it the map size and mark the blocked tiles as solid. It gives back the tiles of the shortest way.

The algorithm is called A* ("A star"). It explores outwards from the start, always continuing from the most promising tile: the one where *steps taken so far* plus *a guess at what is left* is smallest. That guess is the **heuristic**. We use the octile distance, the length of the way if nothing were blocked and diagonals cost 1.4.

`DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES` stops villagers squeezing diagonally past the corner of a tree.

The wrapper means the rest of the game never mentions `AStarGrid2D`. Carriers that keep to the roads will need a second grid, and only this file has to know.

## Smooth movement from slow rules

The rules run 10 times a second, but the screen redraws 60 times or more. A step between tiles takes 4 ticks, or 6 for a diagonal. Drawn only on ticks, the villager would jerk along.

So `Villager.position(fraction)` also takes how far we are between two ticks, and `lerp` finds the point in between. The rules stay simple and exact, and the picture stays smooth.

## Godot ideas used here

**Sprite2D with frames.** `art/villager.png` holds 12 pictures: 4 walking frames for each of 3 directions. `frame_coords` picks one. Walking left is the right-facing row with `flip_h`.

**Y-sorting between nodes.** `Standing` holds both the trees and the villager and has `y_sort_enabled`, so they are sorted together. The villager's position is at the feet, because that is the point being compared.

**`lerp`.** Short for linear interpolation: `a.lerp(b, 0.25)` is the point a quarter of the way from `a` to `b`.

## Exercise (optional)

Make villagers faster on roads.

1. In `Villager`, the length of a step is chosen in `_start_next_step()`. It doesn't know about roads yet. Decide who should tell it.
2. Write a test: the same walk takes fewer ticks with a road.
3. Watch what happens: villagers walk faster on roads but don't choose them. Look up `set_point_weight_scale` in the `AStarGrid2D` documentation to see why, and what to do about it.
