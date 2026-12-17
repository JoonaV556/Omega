class_name ScoutingModule
extends CommandModule


## When ratio of chunks already scouted in a bubble exceeds this treshold, bubble size is increased
const GROW_BUBBLE_TRESHOLD: float = 0.8


var unscouted_chunks: Dictionary[Vector2i, bool]


var ship_pool: ShipPool


## root chunk, radius
var _scout_bubbles: Dictionary[Vector2i, int]


func _init() -> void:
	_scout_bubbles = {}
	unscouted_chunks = {}
	ship_pool = ShipPool.new()


func _update(delta: float):
	# Create new bubbles for owned chunks
	for owned_c in brain.owned_chunks:
		if !_scout_bubbles.has(owned_c):
			_scout_bubbles[owned_c] = 1

	# Update chunks pending scouting with circular bubbles around owned chunks
	for bubble_coordinate in _scout_bubbles.keys():
		var radius := _scout_bubbles[bubble_coordinate]

		# Get chunks in radius
		var chunks_in_radius := get_coords_within_circle(bubble_coordinate, radius)

		var chunks_num := float(chunks_in_radius.size())

		var scouted_num := 0

		for chunk in chunks_in_radius:
			if brain.scouted_chunks.has(chunk):
				scouted_num += 1
			
			var is_scouted := brain.is_scouted(chunk)

			var is_planned_for_scouting := is_scouting_pending(chunk)

			# Remove already scouted chunks from plan
			if is_planned_for_scouting and is_scouted:
				unscouted_chunks.erase(chunk)

			# Add new chunks to scouting plan
			if not is_planned_for_scouting and not is_scouted:
				unscouted_chunks[chunk] = true

		# Increase bubble size if enough chunks are already scouted
		if (scouted_num / chunks_num) >= GROW_BUBBLE_TRESHOLD:
			_scout_bubbles[bubble_coordinate] += 1


func is_scouting_pending(chunk: Vector2i) -> bool:
	return unscouted_chunks.has(chunk)


func get_coords_within_circle(coord: Vector2i, radius: int) -> Array[Vector2i]:
	var coords: Array[Vector2i] = []
	if radius < 0:
		return coords

	for x in range(coord.x - radius, coord.x + radius + 1):
		for y in range(coord.y - radius, coord.y + radius + 1):
			var offset := Vector2i(x - coord.x, y - coord.y)
			if offset.length_squared() <= radius * radius:
				coords.append(Vector2i(x, y))

	return coords