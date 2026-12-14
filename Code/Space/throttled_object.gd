## RefCounted object with a custom _update interval. May skip ticks after long updates.
@abstract class_name ThrottledObject
extends RefCounted


var seconds_between_ticks: float = 0.25

var _accumulated_delta: float = 0.0
var _last_process_tick_usec: int = 0
var _scene_tree: SceneTree


func _init() -> void:
	var main_loop := Engine.get_main_loop()
	if main_loop is SceneTree:
		_scene_tree = main_loop
		_last_process_tick_usec = Time.get_ticks_usec()
		_scene_tree.process_frame.connect(_on_process_frame)


func _on_process_frame() -> void:
	var current_tick_usec := Time.get_ticks_usec()
	var delta := (current_tick_usec - _last_process_tick_usec) / 1_000_000.0
	_last_process_tick_usec = current_tick_usec
	_update(delta)


func _update(delta: float) -> void:
	_accumulated_delta += delta

	if _accumulated_delta >= seconds_between_ticks:
		_throttled_update(_accumulated_delta)

		_accumulated_delta -= seconds_between_ticks


@abstract
func _throttled_update(delta: float) -> void