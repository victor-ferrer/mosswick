extends "res://tests/test_case.gd"
## Every situation the rules can report must have words for the player.


func test_every_obstacle_has_a_message() -> void:
	for kind: Obstacle.Kind in Obstacle.Kind.values():
		var obstacle := Obstacle.new(kind)
		obstacle.terrain = Catalog.WATER
		obstacle.building = Catalog.MILL
		var name: String = Obstacle.Kind.find_key(kind)
		check_true(not Messages.about_obstacle(obstacle).is_empty(), name)
	check_equal(Messages.about_obstacle(null), "", "no obstacle")


func test_every_delivery_status_has_a_message() -> void:
	for status: Delivery.Status in Delivery.Status.values():
		if status != Delivery.Status.NO_GOODS:
			check_true(Messages.DELIVERY_STATUS.has(status), Delivery.Status.find_key(status))


func test_shortage_messages() -> void:
	check_equal(Messages.about_shortage(Catalog.GRAIN, true),
			"Used faster than it is made", "too slow")
	check_equal(Messages.about_shortage(Catalog.GRAIN, false),
			"Nobody makes grain", "no Farm")


func test_every_setting_has_a_name() -> void:
	for entry in GameSettings.entries():
		check_true(Messages.SETTINGS.has(entry.property), entry.property)


func test_work_messages() -> void:
	var mill := Building.new(Catalog.MILL, Vector2i.ZERO)
	check_equal(Messages.about_work(mill), "Waiting for grain", "without grain")
	mill.change_amount(Catalog.GRAIN, 1)
	mill.tick()
	check_true(Messages.about_work(mill).begins_with("Working"), "at work")
	var farm := Building.new(Catalog.FARM, Vector2i.ZERO)
	check_equal(Messages.about_work(farm), "Stopped: no room for more grain", "full")
