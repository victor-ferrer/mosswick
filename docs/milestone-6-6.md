# Milestone 6.6: free carriers, and settings

Two changes. Carriers no longer belong to a Storehouse, and the game has settings.

## Carriers of their own

The game starts with five carriers in the clearing. A Storehouse is now only a place to keep things.

| Hands | Where they can walk |
|---|---|
| Empty | Anywhere, by the shortest way |
| Full | Only on roads, from door to door |

- A Farm and a Mill joined by road work without any Storehouse. Only the flour has nowhere to go, so the Mill stops at 10.
- With nothing to do, carriers step off the road and wait nearby.
- A door serves one carrier at a time. The next one waits a moment.
- You can build where a carrier stands. They come out by the new door.
- Removing a Storehouse no longer costs you carriers.

Buildings no longer bring more carriers, so the number you start with is the number you have.

### One class, used twice

Milestone 5 had a class that knew which *roads* were joined. Carriers with empty hands ask the same question about *open ground*. Instead of copying the code, `RoadNetwork` became `WalkNetwork`, and there are two of them. `Logistics` picks one in a single line:

```gdscript
return _ground if carrier.carrying == null else _roads
```

### Never leave empty-handed

*Added just after the milestone.* A carrier who brings grain to the Mill used to walk away with nothing, while flour waited inside for someone else. Now whoever brings something looks for something to take from the same building:

1. The oldest request that this building can serve.
2. If there is none, something it has made, for a Storehouse.

This lets a job jump the queue, because the carrier is already at the door. We measured it over ten minutes of game time, with two Farms, a Mill and a Storehouse in a row:

| Carriers | Tiles between doors | Flour before | Flour after |
|---|---|---|---|
| 1 | 6 | 19 | 41 |
| 2 | 12 | 19 | 40 |
| 3 | 12 | 28 | 60 |
| 5 | 12 | 54 | 95 |
| 5 | 6 | 97 | 97 |

The last row shows no gain because the carriers were already fast enough. There, the Farms are the limit: an optimization only helps where the slowest part is.

## Settings

Choose **Settings** on the title screen. Changes are saved at once and apply to the next game you start.

```
GameSettings      what can be adjusted, with limits and starting values
SettingsFile      saves and loads them
settings_screen   makes a row for each one
```

To add a setting, write one line in `GameSettings`:

```gdscript
@export_range(1, 20) var carriers := 5
```

and give it a name in `Messages.SETTINGS`. The screen finds it by asking the class for its own properties. This is called **reflection**. A test fails if you forget the name.

### Never trust a file

The player can edit the settings file, and an old version of the game may have written it. `SettingsFile` keeps numbers within their limits and ignores what it doesn't know. The tests feed it 900 carriers, -3 carriers and "lots" of carriers.

## Godot ideas used here

**`user://`.** A folder where a game may write. In a browser it is kept in the browser's own storage, so it stays on that computer.

**`ConfigFile`.** Reads and writes simple files with sections and values.

**`@export_range`.** Gives a property limits. The Inspector uses them, and so does our settings screen.

**Handing things in.** The game loads the saved settings only if nobody gave it any. The tests hand in their own, so your settings never change their result.

## Exercise (optional)

Add a setting of your own: how much grain a new Farm starts with.

1. Add the line and the name. Look at the settings screen before you do anything else.
2. The number lives in `data/buildings/farm.tres` now. Who should pass the setting on to a new Farm?
3. Would changing the Farm's resource directly be a good idea? Remember that every Farm shares it.
