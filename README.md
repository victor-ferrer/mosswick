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

## Architecture

The game rules know nothing about the screen. They are plain classes in `src/sim`, and everything the player sees or clicks is built around them. That is why the tests can run a whole village without opening a window.

An arrow means "uses":

```mermaid
flowchart TD
    title["src/title<br>Title screen"]
    settings["src/settings<br>Settings"]
    game["src/game<br>Game screen and tools"]
    view["src/view<br>Drawing and camera"]
    ui["src/ui<br>Panels and messages"]
    sim["src/sim<br>Game rules"]
    data["data<br>Items, terrains, buildings"]

    title -->|opens| game
    title -->|opens| settings
    title -->|clock| sim
    game --> settings
    game --> view
    game --> ui
    game --> sim
    settings --> ui
    view --> sim
    ui --> sim
    sim --> data
```

Rules to keep:

- `src/sim` never uses another `src` folder, a node, or the mouse and keyboard.
- `src/view` and `src/ui` don't use each other. `game.gd` connects them.
- Only the tools and `game.gd` change the world. Views and panels just read it.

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

### The rules

| Class | Its job |
|---|---|
| `World` | Holds the map, the villagers and the logistics, and moves them on one tick at a time |
| `GameMap` | The grid: terrain, trees, roads and buildings. Sends a signal when a road or building changes |
| `Building` | One building: its stock and its work. What all Farms share is in `BuildingType` |
| `Villager`, `Carrier` | Someone who walks from tile to tile. A carrier is a villager who can hold goods |
| `Logistics` | Decides what gets delivered, by whom, and what each carrier does next |
| `Delivery` | One request for one item, with its status |
| `WalkNetwork` | Which places are joined, and the way between them. One for roads, one for open ground |
| `Pathfinder` | Wraps Godot's `AStarGrid2D` |
| `MapLoader` | Turns a JSON file into a `GameMap`, or says what is wrong with it |
| `Catalog` | Every item, terrain and building in `data`, by name |

### From one frame to the next

1. `SimClock` turns the time since the last frame into whole ticks, 10 per second. The rules behave the same on slow and fast computers.
2. For each tick, `World.tick()` moves the villagers, then the work in the buildings, then `Logistics`.
3. `Logistics` moves the carriers, checks their jobs if a road has changed, lets those who have arrived pick up or drop off, posts new requests and gives them to free carriers.
4. The villager views draw people between two ticks, so walking looks smooth.

Changes that happen now and then, such as a new road, don't wait for a tick. The tool changes the `GameMap`, its signal goes out, and the views and walk networks update themselves.

### How a delivery works

1. A Mill with room for grain posts a request. If there is a Storehouse, what a Farm or Mill has made gets a collection, which takes it there.
2. `Logistics` looks for the nearest building by road that has the item, and the nearest free carrier. Requests go first, then collections, oldest first.
3. If something is missing, the status says what: no goods, no road, or no carrier who can get there. The task panel shows it.
4. The carrier walks over open ground to fetch the item, and by road to deliver it.
5. Before leaving, they take something back from the same building if anyone wants it.

### Decisions behind the code

- **Facts, not sentences.** The rules answer with an `Obstacle` or a status. `Messages` turns it into words, so nearly all the text is in one file.
- **Buildings are data.** The rules, toolbox and info panel read a building's size, door and work from its file in `data/buildings`.
- **Our own clock** instead of `_physics_process`, so that a test can run a thousand ticks at once.
- **Maps in JSON**, easy to read, compare and edit by hand.
- **No threads in the web version**, because GitHub Pages can't send the headers they need.

### Where to add things

| To add | Change |
|---|---|
| A building | A file in `data/buildings`, its entry in `Catalog`, its images in `art`, and its action in the Input Map |
| An item | A file in `data/items`, and its entry in `Catalog` |
| A setting | A line in `GameSettings`, and its name in `Messages.SETTINGS`. Then use it in `game.gd` |
| A reason not to build | A kind in `Obstacle`, the check in `GameMap` or `World`, and its words in `Messages` |

A building can use one kind of item and make one kind of item. More than that needs changes in `Building` and `Logistics`.
