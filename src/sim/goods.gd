extends RefCounted
## The things that villagers make, carry and store.

enum Type { GRAIN, FLOUR }

## Stands for empty hands.
const NOTHING := -1

const LABELS := {
	Type.GRAIN: "Grain",
	Type.FLOUR: "Flour",
}
