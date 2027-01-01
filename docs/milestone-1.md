# Milestone 1: map, camera, tile picking

Press Play to see the first map. Move with WASD, the arrow keys or by dragging with the right button, zoom with the wheel, and point at a tile to read what it is.

## How the pieces fit

```
maps/first_clearing.json
        |  MapLoader checks it
        v
     GameMap            rules: what is where, and what it allows
        |
        v
      game.gd           joins the two sides
        |
        v
TerrainView, TileCursor, MapCamera      what you see
```

Nothing in `src/sim` knows about `src/view`. That is why the tests can check maps without a screen.

## Godot ideas used here

**TileMapLayer and TileSet.** A `TileSet` cuts an image into tiles. A `TileMapLayer` remembers which tile goes in each cell and draws them quickly. Ours holds no rules: it is only a picture of `GameMap`.

**Camera2D.** Moving the camera moves the view, not the map. A tile's position in the world never changes.

**World and screen positions.** The mouse gives a place on the screen. `get_global_mouse_position()` turns it into a place in the world, taking the camera and zoom into account. Dividing by the tile size and rounding down then gives the tile. All of tile picking is that one line in `grid.gd`.

**CanvasLayer.** Holds the interface, so the camera doesn't move it.

**Unhandled input.** The interface gets clicks and keys first. `_unhandled_input()` receives what is left, so the wheel over a future scrolling panel won't zoom the map.

## The angled view

The grid is made of plain squares, drawn 64 wide and 48 high. Squashing them makes the land look seen from an angle, while the maths stays simple. Later, trees and buildings will be drawn taller than their tile, which does the rest.

## Changing the map or the art

- Edit the letters in `maps/first_clearing.json`. If something is wrong, the game tells you the row and column.
- Paint over `art/terrain.png`. Milestone 6.7 explains how its pictures are arranged.

The `objects` list is empty for now. Trees arrive in milestone 2, once there is something to draw them with.

## Exercise (optional)

Add a sixth terrain, `marsh`, where you can walk but not build.

1. Copy `data/terrains/dirt.tres` in Godot, change it in the Inspector, and add it to `Catalog`.
2. Give it a `layer` of its own, and move the ones above it up by one. Run the tests. Some fail: read what they ask for.
3. Add colours and a drawing to `tools/make_terrain_art.gd` and run it, then add the new rows of tiles to `art/terrain.tres` (in Godot's TileSet editor, "Create Tiles in Non-Transparent Texture Regions" does it at once).
4. Give it a letter in the map's legend and put some by the lake.
