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

## Part 4: small things and shadows

Flowers grow on the grass, mushrooms and ferns in the forest, pebbles lie on the dirt, and lily pads and reeds are in the water. Buildings have shadows.

### Scattered, but never random

`DetailView` gives every tile a number with `hash(tile)`. Of 100 possible results, the lowest 14 mean flowers, if the tile is grass. The same tile always gives the same number, so nothing has to be saved. If you build on the flowers, they go. Remove the building, and the same flowers come back.

Reeds only grow in water with land just below it, so they always stand at a bank.

Details mean nothing to the rules. That is why they are in `src/view`, and not in the map file. They are small and flat, so that nobody takes them for an obstacle.

### One light

All the pictures are lit from the upper left, so shadows fall to the lower right. `ShadowView` takes the ground under a building and stretches it that way, further for taller buildings. Each building's file says how tall it looks and where its walls touch the ground.

The order of the nodes in `game.tscn` is the order of drawing: land, details, roads, shadows, and then everything that stands.

## Part 5: buildings and villagers

The three buildings and the villagers have been redrawn with more detail. Their sizes and doors are the same, so nothing else had to change. That is what "one replaceable image" in the plan was for.

### Where the detail comes from

Most of it is not more things, but more **light**:

- Everything is brighter on the upper left and darker on the lower right. A flat oval looks round as soon as it has four shades, and that is all `_ball()` does.
- Walls are darker just below the roof. Without that line of shade, a roof seems to float.
- A little randomness where one shade meets the next hides the line between them. This is called **dithering**.

After that come the small things that tell you who lives there: barrels, sacks, a lantern, window boxes and a scarecrow.

### Walking

A villager still has only four frames. The arms now swing against the legs, and the body rises a little with each stride. Two moving parts that disagree look far more alive than one.

## Exercise (optional)

1. In `tools/make_terrain_art.gd`, change the wobble in `_height()` from `0.03` to `0.1`. Run the script and then the game.
2. Now try `0.2`, and run the tests. Which one fails, and what would the player notice?
3. Change `SHORE` to make the river banks wider.
4. In `tools/make_road_art.gd`, set `FILLET` to `1.0`, and then to `20.0`. Which corners change, and which test complains?
5. In `src/view/trees.gdshader`, make a storm: try `TIME * 5.0` and a stronger lean. Why doesn't a larger `REACH` work without changing the tree image?
6. Add a sixth detail, such as tree stumps in the forest. Draw it in `tools/make_detail_art.gd` first, and let the tests tell you what is missing.
7. Give the Farm a second scarecrow in `tools/make_building_art.gd`, or dress the carriers in another colour in `tools/make_villager_art.gd`.
