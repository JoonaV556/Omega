class_name Camera2DWorldAudioVolume
extends Node

## Adjusts volume of defined audio bus based on camera zoom level, to simulate camera distance from audio source.

@export var camera: Camera2D
@export var world_bus_name: StringName = &"World"
@export_range(0.001, 10.0, 0.001) var reference_zoom := 1.0

var _bus_index := -1
var _base_volume := 1.0
var _last_volume := INF


func _ready() -> void:
	if camera == null:
		camera = get_parent() as Camera2D

	if camera == null:
		push_warning("Camera2DWorldAudioVolume requires a Camera2D.")
		set_process(false)
		return

	_bus_index = AudioServer.get_bus_index(world_bus_name)
	if _bus_index < 0:
		push_warning("Audio bus '%s' was not found." % world_bus_name)
		set_process(false)
		return

	_base_volume = clampf(AudioServer.get_bus_volume_linear(_bus_index), 0.0, 1.0)
	_update_world_volume()


func _process(_delta: float) -> void:
	_update_world_volume()


func _update_world_volume() -> void:
	var zoom_ratio := minf(camera.zoom.x, camera.zoom.y) / reference_zoom
	var linear_volume := clampf(_base_volume * zoom_ratio, 0.0, 1.0)
	if is_equal_approx(linear_volume, _last_volume):
		return

	AudioServer.set_bus_volume_linear(_bus_index, linear_volume)
	_last_volume = linear_volume