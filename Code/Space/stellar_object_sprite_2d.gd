class_name StellarObjectSprite2D
extends Sprite2D

var _cached_texture: Texture

var radius_pixels: float

var object: OrbitalBody

var chunk: SpaceChunk


func set_radius_pixels(value: float) -> void:
	radius_pixels = value

	_cached_texture = texture

	texture = null

	queue_redraw()


func _draw() -> void:
	if _cached_texture == null:
		return
	var diameter := radius_pixels * 2.0
	
	# Adjust light occluder scale
	var l_occ := get_node_or_null("%LightOccluder2D") as LightOccluder2D

	if l_occ:
		l_occ.z_as_relative = true
		l_occ.z_index = -1

	if l_occ and l_occ.occluder:
		var base_radius := 0.0
		for point in l_occ.occluder.polygon:
			base_radius = maxf(base_radius, maxf(absf(point.x), absf(point.y)))

		if base_radius > 0.0:
			l_occ.scale = Vector2.ONE * (radius_pixels / base_radius)

	# Draw sprite with correct scale
	draw_texture_rect(_cached_texture, Rect2(-radius_pixels, -radius_pixels, diameter, diameter), false)
		
