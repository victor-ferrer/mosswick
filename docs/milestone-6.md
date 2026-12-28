# Milestone 6: production

Join a Storehouse, a Farm and a Mill by road, and leave them alone. Grain grows, the Mill grinds it, and flour piles up in the Storehouse. The Mill's sails turn while it works.

| Building | Uses | Makes | Takes |
|---|---|---|---|
| Farm | Nothing | 1 grain | 8 seconds |
| Mill | 1 grain | 1 flour | 6 seconds |

Farms and Mills hold up to 10 of each item. A Storehouse has no limit.

## The rules

- A Mill always asks for grain until it holds 10.
- A Storehouse always collects what Farms and Mills have made.
- Requests come before collections, so a hungry Mill is served first.
- A building stops when it has no room for what it makes, or nothing to make it from. Point at it to see which.

## The chain balances itself

Nobody plans the work. If carriers are too busy to collect flour, the Mill fills up and stops. It then needs no more grain, so the carriers are free again, and they collect the flour. This is called **back pressure**, and real factories use it too.

## Making it fast enough

The first version was correct but slow: with 32 buildings, a tick took 20 milliseconds on the development computer, and browsers are slower than that. There were 350 deliveries, and each one searched all buildings and carriers.

Most of them were asking the same question. If one request from a Mill can't be served, the other nine from that Mill can't either. `_give_out_work()` now remembers the first answer and copies it. The same tick takes under 3 milliseconds.

The lesson is the order: make it work, test it, measure it, and only then make it fast. The tests showed that the quick version still did the same thing.

## Exercise (optional)

Add a building of your own that turns flour into something new.

1. Choose something that belongs in Mosswick. Acorn cakes, perhaps.
2. Make files for the item and the building in `data`, by copying the ones for flour and the Mill, and add them to `Catalog`. Run the tests and see what they ask for.
3. Draw it in `tools/make_building_art.gd` and its icon in `tools/make_icon_art.gd`. Add an input action for its key in the project settings. The button appears in the toolbox by itself.
4. You shouldn't need to change `logistics.gd` at all. Why not?
