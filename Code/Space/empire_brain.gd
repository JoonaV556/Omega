class_name EmpireBrain
extends ThrottledObject


var scouted_chunks: Dictionary[Vector2i, bool] = {}


func _throttled_update(delta: float) -> void:
    pass



func share_discovered_chunk(c: Vector2i):
    if scouted_chunks.has(c):
        return

    scouted_chunks[c] = true