class_name SimClock
extends RefCounted
## Turns uneven frame times into evenly spaced simulation ticks.
##
## The game rules will advance only in whole ticks, so they behave the same on
## a slow computer and a fast one. This class knows nothing about nodes or
## drawing, which is what lets the tests run it on its own.

const TICKS_PER_SECOND := 10
const TICK_LENGTH := 1.0 / TICKS_PER_SECOND

## Most ticks handed out in one go. A browser pauses hidden tabs, and without a
## limit the game would try to catch up on all the missed time at once.
const MAX_TICKS_PER_FRAME := 5

var total_ticks := 0

var _leftover := 0.0


## Adds the time since the last frame. Returns how many ticks to run now.
func advance(delta: float) -> int:
	_leftover += delta
	# The tiny margin absorbs rounding, so ten steps of 0.01 s make a full tick.
	var due := int((_leftover + 0.000001) / TICK_LENGTH)
	_leftover = maxf(_leftover - due * TICK_LENGTH, 0.0)
	var ticks := mini(due, MAX_TICKS_PER_FRAME)
	total_ticks += ticks
	return ticks


## How far we are between two ticks, from 0 to 1. Drawing code will use it to
## smooth movement.
func fraction() -> float:
	return clampf(_leftover / TICK_LENGTH, 0.0, 1.0)
