class_name Camera2DLookFar
extends Node

## Makes camera follow node2D target. 
## If look far action is held down, allows moving the camera around the target within a circular radius.

@export var target : Node2D

## Rad pixels
@export_range(0.0, 5000.0, 1.0) var far_camera_radius := 1000.0

var _cam : Camera2D
var _far_offset := Vector2.ZERO


func _ready() -> void:
	_cam = get_parent() as Camera2D


func _process(_delta: float) -> void:
	if target == null:
		return

	if not Input.is_action_pressed("ActivateFarCamera"):
		_far_offset = Vector2.ZERO

	_cam.global_position = target.global_position + _far_offset


func _input(event: InputEvent) -> void:
	if not Input.is_action_pressed("ActivateFarCamera"):
		return

	var mouse_motion := event as InputEventMouseMotion
	if mouse_motion == null:
		return

	_far_offset = (_far_offset + mouse_motion.relative / _cam.zoom).limit_length(far_camera_radius)