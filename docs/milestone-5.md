# Milestone 5: goods, carriers and tasks

> Since milestone 6.6, carriers no longer live in a Storehouse, and `RoadNetwork` is called `WalkNetwork`. This page describes the game as it was in milestone 5.
>
> The task list no longer says "Nothing to deliver". Goods that don't exist yet are not tasks, so they have their own row below the tasks, such as "Mill: 9 grain short". It says whether they are used faster than they are made, or nobody makes them.

Place a Storehouse, a Farm and a Mill, and join their doors with a road. Each Storehouse is home to three carriers. A Farm starts with 10 grain, and a Mill asks for 6. Point at a building to see what is inside.

The task list on the right (T hides it) shows every request, oldest first:

| It says | What to do |
|---|---|
| Nothing to deliver | Nobody has any of it left |
| No road between the doors | Join the two buildings |
| No carrier on this road | Join a Storehouse to the road |
| Waiting for a carrier | All carriers are busy |
| On its way | Nothing, a carrier has it in hand |

Click a task to look at it. The camera goes there and the buildings light up.

## Who does what

```
Building        knows what it holds and how much it wants
Delivery        one request for one item, with its status
Carrier         a Villager with a home, a job and something in their hands
RoadNetwork     knows which doors are joined, and the way between them
Logistics       posts the requests and gives them to carriers
```

On every tick, `Logistics` moves the carriers, posts a request for each missing item, and gives the oldest ones to the nearest free carriers.

## Ideas worth knowing

**Deciding from the facts.** A carrier has no list of steps to follow. `_target_of()` looks at the job and the hands, and works out where to go:

| Job | Hands | Goes to |
|---|---|---|
| Yes | Empty | Where the item is |
| Yes | Full | Where the item is wanted |
| No | Full | The nearest Storehouse |
| No | Empty | Home |

When a road breaks, the job goes back in the list, and the same table says what happens next. There is no special case for "the road broke while carrying".

**Promised goods.** If a Farm has one grain and a carrier is coming for it, a second carrier must not be sent for the same one. `_can_supply()` takes those away before counting what is left.

**Numbering networks.** "Are these two doors joined?" is asked many times a second. Instead of finding a path each time, `RoadNetwork` gives every group of touching roads a number whenever a road changes. Two doors are joined if their numbers match. The method is called **flood fill**, like the paint bucket in a drawing program.

**Testing with chance.** One test changes roads at random for 3,000 ticks and checks after each one that no grain was lost. It tries situations nobody would think of. The random seed is fixed, so a failure can be repeated.

## Godot ideas used here

**Inheritance.** `Carrier` extends `Villager`, so it can already walk.

**Scenes as templates.** `villager_view.tscn` is now its own scene. `instantiate()` makes a new copy for each carrier.

**Containers.** The task list uses a `VBoxContainer`, which stacks its children, inside a `ScrollContainer`.

**Mouse filters.** Each interface node can stop a click, pass it to its parent, or ignore it. The first version of the list let clicks through, so choosing a task also sent the villager walking. The wheel leaked through as well and zoomed the map, so `MapCamera` now asks `gui_get_hovered_control()` whether the mouse is over the interface.

## Exercise (optional)

Give the player a way to put a task first.

1. Decide what "first" means: `deliveries` is in order of age, and `_give_out_work()` goes through it from the start.
2. Write a test: with one free carrier, the chosen task is done before older ones.
3. Add it to the task list, for example with a right-click on a row.
