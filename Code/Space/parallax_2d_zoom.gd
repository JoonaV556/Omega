extends Parallax2D

@export var camera: Camera2D
@export var zoom_influence: float = 1.0 # 1.0 = full zoom, 0.3 = distant parallax

func _process(_delta: float) -> void:
	if camera == null:
		return
	var z := camera.zoom
	scale = Vector2.ONE.lerp(z, zoom_influence)
