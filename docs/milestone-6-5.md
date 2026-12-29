# Milestone 6.5: the toolbox

> Since milestone 6.6, carriers stay when a Storehouse is removed.

A small milestone between two large ones. The buttons along the bottom are now a toolbox with icons, and buildings can be removed.

| Tool | Key | How to use it |
|---|---|---|
| Storehouse, Farm, Mill | 1, 2, 3 | Click where the door should open |
| Remove building | B | Click a building |
| Lay road | R | Hold the left button and drag |
| Remove road | X | Hold the left button and drag |

Point at an icon and the title of the toolbox tells you what it is. Click a tool again, or press Esc, to put it away.

## What happens when you remove a building

There is no undo, so the building turns red first and the panel says what you will lose.

- What is inside is lost.
- The carriers of a Storehouse leave, with anything in their hands.
- Requests from the building disappear.
- A carrier who was bringing something there takes it to a Storehouse.
- A carrier who already picked something up there finishes the delivery.
- If a Storehouse goes, another one collects instead.

## The idea: ghosts

Putting a building down is easy, because nothing knows about it yet. Taking it away is harder: by then the map, the pathfinder, the pictures, the deliveries and the carriers all remember it. Anything that still remembers a building that is gone is a **ghost**, and ghosts cause strange bugs much later.

`GameMap` announces `building_removed`, and everyone who remembers buildings cleans up after themselves. To check that nobody forgot, one test places and removes buildings at random for 4,000 ticks and looks for ghosts after each one.

## Godot ideas used here

**A component is a scene with a small interface.** `toolbox.tscn` can be placed in any scene. From outside it has one signal, `tool_chosen`, and a few functions such as `show_choice()`. It doesn't know what the tools do.

**StyleBox.** The look of a button is a `StyleBoxFlat`: colour, border and round corners. Each state, such as normal, hover and pressed, has its own.

**Icons need words.** A picture alone is a guessing game for new players. The title names the tool under the mouse, and each button shows its key.

## Exercise (optional)

Ask before removing a building that isn't empty.

1. Look up `ConfirmationDialog` in the Godot documentation.
2. Decide who should show it. `RemovalTool` knows what was clicked, but should it know about windows?
3. What happens if the building changes while the question is open?
