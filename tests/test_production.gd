extends "res://tests/test_case.gd"

const Building := preload("res://src/sim/building.gd")
const Goods := preload("res://src/sim/goods.gd")

const GRAIN := Goods.Type.GRAIN
const FLOUR := Goods.Type.FLOUR


func _build(type: Building.Type) -> Building:
	return Building.new(type, Vector2i.ZERO)


func _run(building: Building, ticks: int) -> void:
	for i in ticks:
		building.tick()


func test_a_full_farm_stops() -> void:
	var farm := _build(Building.Type.FARM)
	_run(farm, 500)
	check_equal(farm.amount_of(GRAIN), Building.LIMIT, "grain")
	check_true(not farm.is_working(), "stopped")
	check_true(farm.work_problem().contains("no room"), "says why")


func test_a_farm_grows_when_there_is_room() -> void:
	var farm := _build(Building.Type.FARM)
	farm.change_amount(GRAIN, -1)
	_run(farm, Building.RULES[Building.Type.FARM].ticks - 1)
	check_equal(farm.amount_of(GRAIN), 9, "one tick before it is ready")
	check_true(farm.is_working(), "working")
	_run(farm, 1)
	check_equal(farm.amount_of(GRAIN), 10, "ready")
	check_equal(farm.total_made, 1, "made")


func test_a_mill_needs_grain() -> void:
	var mill := _build(Building.Type.MILL)
	_run(mill, 200)
	check_equal(mill.amount_of(FLOUR), 0, "nothing from nothing")
	check_true(mill.work_problem().contains("grain"), "says what is missing")
	mill.change_amount(GRAIN, 2)
	_run(mill, 1)
	check_equal(mill.amount_of(GRAIN), 1, "takes one grain when it starts")
	_run(mill, 500)
	check_equal(mill.amount_of(FLOUR), 2, "one flour per grain")


func test_a_full_mill_keeps_its_grain() -> void:
	var mill := _build(Building.Type.MILL)
	mill.change_amount(FLOUR, Building.LIMIT)
	mill.change_amount(GRAIN, 3)
	_run(mill, 200)
	check_equal(mill.amount_of(GRAIN), 3, "grain")
	check_equal(mill.amount_of(FLOUR), Building.LIMIT, "flour")


func test_a_storehouse_makes_nothing() -> void:
	var storehouse := _build(Building.Type.STOREHOUSE)
	_run(storehouse, 200)
	check_equal(storehouse.total_made, 0, "made")
	check_equal(storehouse.work_problem(), "", "and that is no problem")
