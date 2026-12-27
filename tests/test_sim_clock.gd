extends "res://tests/test_case.gd"

const SimClock := preload("res://src/sim/sim_clock.gd")


func test_short_frame_gives_no_tick() -> void:
	var clock := SimClock.new()
	check_equal(clock.advance(0.05), 0, "ticks after half a tick")
	check_true(is_equal_approx(clock.fraction(), 0.5), "halfway to the next tick")


func test_small_frames_add_up() -> void:
	var clock := SimClock.new()
	for i in 100:
		clock.advance(0.01)
	check_equal(clock.total_ticks, 10, "ticks in one second")


func test_frame_rate_does_not_change_the_result() -> void:
	var slow := SimClock.new()
	var fast := SimClock.new()
	for i in 20 * 30:
		slow.advance(1.0 / 20)
	for i in 144 * 30:
		fast.advance(1.0 / 144)
	check_equal(slow.total_ticks, 300, "ticks in 30 s at 20 fps")
	check_equal(fast.total_ticks, 300, "ticks in 30 s at 144 fps")


func test_long_pause_is_limited() -> void:
	var clock := SimClock.new()
	check_equal(clock.advance(60.0), SimClock.MAX_TICKS_PER_FRAME, "ticks after a minute away")
	check_equal(clock.advance(0.0), 0, "missed time is dropped")
