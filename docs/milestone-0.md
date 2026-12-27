# Milestone 0: publishing

The game does nothing yet. The point is that every later change reaches the browser by itself.

## Godot ideas used here

**Project.** A folder with a `project.godot` file. `res://` means "the root of that folder".

**Node.** The building block of everything on screen. A `Label` shows text; a `Control` is an area of interface.

**Scene.** A tree of nodes saved in a `.tscn` file. `src/title/title_screen.tscn` is a `Control` with three labels. `project.godot` names it as the main scene, so it opens first.

**Script.** A `.gd` file attached to a node. Godot calls certain functions for you:

- `_ready()` once, when the node and its children are in place
- `_process(delta)` every frame, with the seconds since the last one
- `_draw()` when the node needs redrawing, which `queue_redraw()` asks for

**RefCounted.** A plain object that isn't a node. `src/sim/sim_clock.gd` is one. All game rules will be like this, so tests can run them without a screen.

## Why there is a clock

Frames arrive unevenly: 144 per second on one computer, 20 on another. If rules ran once per frame, villagers would walk faster on better computers. `SimClock` turns frame time into 10 equal ticks per second, and rules will run once per tick. `fraction()` says how far we are between two ticks, so movement can still look smooth. The fireflies already use it.

## From push to live page

`.github/workflows/publish.yml` has two jobs. **Test and build** runs on every pull request and every push to `main`. **Publish** runs only on `main`, and only if the first job passed.

The build is single-threaded. Threaded Godot builds need special server headers that GitHub Pages can't send, and one of the tests guards that setting.

## Exercise (optional)

Make the fireflies fade out for a moment when you click.

1. Add an `_unhandled_input(event)` function to `title_screen.gd`.
2. Check for `event is InputEventMouseButton and event.pressed`.
3. Store the current `_clock.total_ticks` in a variable.
4. In `_draw()`, dim the fireflies for the 10 ticks after it.

If clicks never arrive, look up `mouse_filter` in the `Control` documentation. Finding out why is the real exercise.
