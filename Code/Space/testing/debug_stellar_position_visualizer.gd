class_name StellarPositionVisualizer
extends Node2D

@export var stellar_chunk_coords: Vector2i

@export var stellar_pos_coords: Vector2

@export var visual_circle_radius: float = 100.0


func _process(_delta: float) -> void:
	# Convert the configured stellar position to scene/world space and redraw once.
	if !is_instance_valid(SpaceChunkRenderer.instance):
		return

	global_position = SpaceChunkRenderer.instance.to_world_coorindates(
		stellar_chunk_coords,
		stellar_pos_coords
	)
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, visual_circle_radius, Color.GREEN, true)
