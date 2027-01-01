# Milestone 6.7: better graphics

This milestone comes before builders and materials (milestone 7), which now wait. It changes only how the game looks. The rules and the map files stay the same.

## Part 1: soft terrain edges

Land used to change from one tile to the next in a straight line, so every slope looked like a staircase. Now borders curve, water has a bank, and rock stands up from the ground.

### The dual grid

To draw a border, a tile has to know its neighbours. It has eight of them, which gives 256 combinations. Even after leaving out those that look the same, 47 pictures are needed for each terrain.

The trick is to move the pictures, not the tiles. Each picture sits half a tile up and to the left, where four tiles meet:

```
 tile | tile
   +--|--+
   | pic |      one picture shows a quarter of each of the four
---|--+--|---
   |     |
   +--|--+
 tile | tile
```

Now a picture has to know about only four tiles, and each either has the terrain or doesn't. That makes 2 x 2 x 2 x 2 = 16 combinations. Number the corners 1, 2, 4 and 8, add up the ones that have it, and the sum is the column in `art/terrain.png`. The roads have used the same counting since milestone 2, with sides instead of corners.

### Layers

What if three terrains meet? Each terrain has its own `TileMapLayer`, stacked in this order:

| Layer | Terrain |
|---|---|
| 4 | Rock |
| 3 | Forest floor |
| 2 | Grass |
| 1 | Dirt |
| 0 | Water |

A lower layer continues below the higher ones, so there is never a hole. Dirt reaches a little further than the rest. Wherever land meets water, that extra strip shows as a bank, and nobody had to draw "forest next to water".

### Borders that join

Two neighbouring pictures must agree on where the border crosses from one to the other. `make_terrain_art.gd` treats each picture as a small hill: height 1 at the corners that have the terrain, 0 at the others, and smooth in between. The border is where the height is one half, like a contour line on a map.

Along one side of a picture, the height depends only on the two corners at its ends. The next picture has the same two corners, so it gets the same line. A little wobble makes it look natural. The wobble repeats with every picture, so it matches too.

### The picture must not lie

You still build on square tiles. However much a border curves, the middle of each tile must show its real terrain. A test checks that for every picture.

## Part 2: worn roads

Roads were made of rectangles. Now they have round ends, curved bends and edges that crumble into loose soil. There are four variants of each shape, so a long road doesn't repeat itself.

### Distance instead of rectangles

`make_road_art.gd` asks one question for every block of a picture: how far is this from the middle of the road? The answer picks the colour:

```
worn middle | surface | rim | loose soil | nothing
0          3.5       7.6   9.2         10.8
```

Round ends come for free, because all the points at the same distance from a line's end form a circle. This is called a **distance field**.

For a bend, each block has two distances, one to each arm. Taking the smaller one gives a sharp corner on the inside. `_join()` takes a little off where the two are nearly the same, and the corner becomes a curve.

### What the tests check

- A road reaches every side where it has a link, equally wide in all pictures, and no other side.
- Carriers' feet are always on the road. A rounder bend would look nicer, but they would walk on the grass.

## Part 3: water and trees that move

Ripples come and go on the water, and the trees sway in the wind.

### Shaders

Changing thousands of pixels from GDScript in every frame would be far too slow. The graphics card can do it, because it works on many pixels at the same time. A **shader** is a small program that it runs once for each pixel, to answer one question: which colour is this one?

There are two, next to the views that use them:

| File | What it does |
|---|---|
| `water.gdshader` | Draws the ripples. They are no longer in the terrain image |
| `trees.gdshader` | Reads each row of the tree image from a little to the side, more so near the top |

A shader can't remember anything from one frame to the next, and pixels can't ask each other. All it has is its own place and the time. So "random" ripples come from a formula that looks random but always gives the same answer for the same place. That way, all the pixels of a ripple agree on where it is.

### Staying chunky

Smooth movement looks wrong on art made of blocks. The shaders move things by whole blocks, and the water changes 8 times per second.

Trees lean at most one block. More would reach the next picture in the image, so a test checks that every tree has that much room.

The rules know nothing about any of this. A tree that sways still blocks the same tile.

## Exercise (optional)

1. In `tools/make_terrain_art.gd`, change the wobble in `_height()` from `0.03` to `0.1`. Run the script and then the game.
2. Now try `0.2`, and run the tests. Which one fails, and what would the player notice?
3. Change `SHORE` to make the river banks wider.
4. In `tools/make_road_art.gd`, set `FILLET` to `1.0`, and then to `20.0`. Which corners change, and which test complains?
5. In `src/view/trees.gdshader`, make a storm: try `TIME * 5.0` and a stronger lean. Why doesn't a larger `REACH` work without changing the tree image?
