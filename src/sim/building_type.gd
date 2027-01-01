class_name BuildingType
extends Resource
## A kind of building. Each one is a file in data/buildings that you can edit in
## Godot's Inspector.

@export var label := ""
@export var picture: Texture2D
## How tall it looks, in pixels. Taller buildings have longer shadows.
@export var height := 0
## Where its walls begin and end along the bottom of the picture, in pixels from
## the left. The shadow starts there.
@export var footing := Vector2i.ZERO
## For the toolbox, 40x40 pixels.
@export var icon: Texture2D
## The input action that picks it, from the Input Map in the project settings.
@export var action: StringName

@export_group("Ground")
## How many tiles it covers.
@export var size := Vector2i.ONE
## The column of the door, counted from 0 at the left. The door is always on the
## bottom edge.
@export var door := 0

@export_group("Work")
## What it turns into something else. Empty if it needs nothing.
@export var uses: ItemType
## What it makes. Empty if it makes nothing.
@export var makes: ItemType
## How long it takes to make one, in ticks. There are 10 in a second.
@export var ticks := 0
## What is inside when it is built.
@export var starts_with: Dictionary[ItemType, int] = {}

@export_group("Storage")
## Whether it takes in what other buildings make.
@export var is_storehouse := false
