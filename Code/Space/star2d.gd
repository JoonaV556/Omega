class_name Star2D
extends StellarObjectSprite2D


func set_radius_pixels(_radius_pixels: float) -> void:
	super(_radius_pixels)

	# Slow down objects inside radius
	var c_shape := get_node("%CollisionShape2D") as CollisionShape2D

	if c_shape:
		var circle := CircleShape2D.new()
		circle.radius = _radius_pixels
		c_shape.shape  = circle

	# Affect navigation
	var nav_obst = get_node('%NavigationObstacle2D') as NavigationObstacle2D
	nav_obst.radius = _radius_pixels


func set_halo_radius(rad: float):
	pass


func set_luminance_radius(rad: float):
	var light := get_node('%PointLight2D') as PointLight2D
	
	if !light or !light.texture:
		return

	# Convert the requested world-space radius to the texture scale of its base texture.
	var texture_radius := light.texture.get_size().x * 0.5

	if texture_radius <= 0.0:
		return
	
	light.texture_scale = rad / texture_radius
