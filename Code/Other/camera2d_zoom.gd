class_name Camera2DZoom
extends Node


# Allows zooming in closer and further away from target
@export var camera: 	Camera2D

@export var zoom_step: 	float 	= 0.05

@export var min_zoom: 	Vector2 = Vector2(0.01, 0.01)
@export var max_zoom: 	Vector2 = Vector2(5.0, 5.0)


func _input(event: InputEvent) -> void:
	if !camera:
		var parent = get_parent() as Camera2D
		
		if parent:
			camera = parent
		else:
			return

	# Allow zooming further away
	var step := zoom_step
	if camera.zoom.x < 1.0:
		step *= camera.zoom.x

	if event.is_action_pressed("ZoomIn"):
		camera.zoom = Vector2(
			minf(camera.zoom.x + step, max_zoom.x),
			minf(camera.zoom.y + step, max_zoom.y)
		)
	if event.is_action_pressed("ZoomOut"):
		camera.zoom = Vector2(
			maxf(camera.zoom.x - step, min_zoom.x),
			maxf(camera.zoom.y - step, min_zoom.y)
		)
