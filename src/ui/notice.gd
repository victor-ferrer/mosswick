class_name Notice
extends Label
## A short message at the top of the screen that goes away by itself.

const SECONDS := 2.5

var _seconds_left := 0.0


func _ready() -> void:
	hide()


func show_message(message: String) -> void:
	text = message
	_seconds_left = SECONDS
	show()


func _process(delta: float) -> void:
	_seconds_left -= delta
	if _seconds_left <= 0.0:
		hide()
