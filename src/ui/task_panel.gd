class_name TaskPanel
extends VBoxContainer
## Lists the pending deliveries, oldest first. Click one to see where it is.
## Deliveries that say exactly the same share a row, except those on their way.
## Below them, one row per building says which goods it is short of. Those are not
## tasks: nobody can deliver what doesn't exist yet.

signal task_chosen(delivery: Delivery)

const SECONDS_BETWEEN_UPDATES := 0.2
const STUCK := Color("ffab7a")
const WAITING := Color("f2efe0")
const MOVING := Color("b8f0a0")

var _logistics: Logistics
var _seconds_left := 0.0
# The delivery shown in each row, and how many share it.
var _shown: Array[Delivery] = []
var _counts: Array[int] = []

@onready var _toggle: Button = $Toggle
@onready var _scroll: ScrollContainer = $Scroll
@onready var _rows: VBoxContainer = $Scroll/Rows


func use_logistics(logistics: Logistics) -> void:
	_logistics = logistics


func _ready() -> void:
	_toggle.toggled.connect(func(is_open: bool) -> void: _scroll.visible = is_open)


func _process(delta: float) -> void:
	_seconds_left -= delta
	if _logistics != null and _seconds_left <= 0.0:
		_seconds_left = SECONDS_BETWEEN_UPDATES
		_update()


# Rows are kept and filled again. Making new ones each time would lose a click
# that is half done.
func _update() -> void:
	# A collection without goods is about to go: someone else got the item first.
	var tasks := _logistics.deliveries.filter(func(delivery: Delivery) -> bool:
			return delivery.status != Delivery.Status.NO_GOODS)
	var shortages := _logistics.deliveries.filter(func(delivery: Delivery) -> bool:
			return delivery.is_shortage())
	_group(tasks + shortages)
	_toggle.text = "Tasks: %d (%s)" % [tasks.size(), Messages.key_for(&"toggle_tasks")]
	while _rows.get_child_count() < _shown.size():
		_rows.add_child(_new_row(_rows.get_child_count()))
	for i in _rows.get_child_count():
		var row: Button = _rows.get_child(i)
		row.visible = i < _shown.size()
		if row.visible:
			_fill(row, _shown[i], _counts[i])
	# The list stops clicks from reaching the map, so it is only as tall as it
	# needs to be.
	var space := size.y - _toggle.size.y - get_theme_constant("separation")
	_scroll.custom_minimum_size.y = minf(_rows.get_combined_minimum_size().y, space)


func _group(deliveries: Array[Delivery]) -> void:
	_shown.clear()
	_counts.clear()
	var row_of: Dictionary[Array, int] = {}
	for delivery in deliveries:
		var key := [delivery.item, delivery.from, delivery.to, delivery.status]
		if row_of.has(key) and delivery.status != Delivery.Status.ON_ITS_WAY:
			_counts[row_of[key]] += 1
		else:
			row_of[key] = _shown.size()
			_shown.append(delivery)
			_counts.append(1)


func _new_row(index: int) -> Button:
	var row := Button.new()
	row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.focus_mode = Control.FOCUS_NONE
	# Clicks stop here. Godot still passes the wheel on to the scrolling list.
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.pressed.connect(func() -> void: task_chosen.emit(_shown[index]))
	return row


func _fill(row: Button, delivery: Delivery, count: int) -> void:
	if delivery.is_shortage():
		_fill_shortage(row, delivery, count)
	else:
		_fill_task(row, delivery, count)


func _fill_shortage(row: Button, delivery: Delivery, count: int) -> void:
	var is_made := _logistics.is_made(delivery.item)
	row.text = "%s: %d %s short\n%s" % [delivery.to.label(), count,
			delivery.item.label.to_lower(), Messages.about_shortage(delivery.item, is_made)]
	_paint(row, WAITING if is_made else STUCK)


func _fill_task(row: Button, delivery: Delivery, count: int) -> void:
	var route := "to %s" % delivery.to.label()
	if delivery.from != null:
		route = "%s to %s" % [delivery.from.label(), delivery.to.label()]
	var amount := "" if count == 1 else "%d " % count
	@warning_ignore("integer_division")
	var seconds := delivery.ticks_waited / SimClock.TICKS_PER_SECOND
	row.text = "%s%s: %s\n%s, %d s" % [amount, delivery.item.label, route,
			Messages.DELIVERY_STATUS[delivery.status], seconds]
	var colour := WAITING
	if delivery.is_stuck():
		colour = STUCK
	elif delivery.status == Delivery.Status.ON_ITS_WAY:
		colour = MOVING
	_paint(row, colour)


func _paint(row: Button, colour: Color) -> void:
	for state: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		row.add_theme_color_override(state, colour)
