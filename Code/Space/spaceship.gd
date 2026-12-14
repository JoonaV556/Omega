class_name SpaceShip
extends RefCounted


var name: String

var position_tracker: VirtualStellarPositionTracker

var fuel_storage: FuelStorage

var is_loaded: bool = false


## Meters per second
var max_speed: float = 50.0


# AI 
var bt_resource: BehaviorTree

var bt_instance: BTInstance


# Fuel
## Fuel consumption in liters
var fuel_consumption_per_meter: float = 0.02

var last_pos: Array = []

# Modules
var modules: Array[ShipModule] = []


func _init() -> void:
	position_tracker = VirtualStellarPositionTracker.new()
	add_module(position_tracker)

	fuel_storage = FuelStorage.new()
	add_module(fuel_storage)

	last_pos.append(position_tracker.current_chunk_coordinates)
	last_pos.append(position_tracker.current_local_position)


func _burn_fuel():
	var new_c_pos := position_tracker.current_chunk_coordinates
	var new_l_pos := position_tracker.current_local_position
	var move_delta_pixels := SpaceUtils.get_interstellar_direction(
		last_pos[0],
		last_pos[1],
		new_c_pos,
		new_l_pos
	).length()

	last_pos[0] = new_c_pos
	last_pos[1] = new_l_pos

	var distance_flown_meters := move_delta_pixels / 16.0

	var fuel_cons = distance_flown_meters * fuel_consumption_per_meter

	fuel_storage.burn(fuel_cons)


func update(delta: float):
	for module: ShipModule in modules:
		module._update(delta)
	
	_burn_fuel()


func get_chunk() -> Vector2i:
	return position_tracker.current_chunk_coordinates


func get_local_position() -> Vector2:
	return position_tracker.current_local_position


func get_max_speed_pixels() -> float:
	return max_speed * 16.0


func get_max_speed_mps() -> float:
	return max_speed


func add_module(mod: ShipModule):
	if !modules.has(mod):
		modules.append(mod)
		mod.ship = self


func get_module(mod_name: StringName) -> ShipModule:
	for mod: ShipModule in modules:
		if mod.get_script().get_global_name() == mod_name:
			return mod
	
	return null
