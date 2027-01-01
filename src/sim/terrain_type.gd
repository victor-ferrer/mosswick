class_name TerrainType
extends Resource
## A kind of ground, and what it allows.

## The name used in map files.
@export var id := ""
@export var label := ""
@export var is_walkable := true
@export var is_buildable := true
## Its place when drawn, counted from 0. Higher ones cover the edges of lower
## ones. The pictures in art/terrain.png are in the same order.
@export var layer := 0
