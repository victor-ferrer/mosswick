class_name TerrainType
extends Resource
## A kind of ground, and what it allows.

## The name used in map files.
@export var id := ""
@export var label := ""
@export var is_walkable := true
@export var is_buildable := true
## Its row in art/terrain.png, counted from 0.
@export var image_row := 0
