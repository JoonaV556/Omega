@tool
extends SpaceshipTask
## ShiptaskFlyto_gd


var target_chunk_position: Vector2i

var target_local_position: Vector2

var target_reached_distance_treshold: float = 5.0

@export var thrust_ease_distance: float = 500.0


var _ship_ctr: SpaceShipController

# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "Spaceship Task - Fly To"


# Called once during initialization.
func _setup() -> void:
	pass


# Called each time this task is entered.
func _enter() -> void:
	target_chunk_position = blackboard.get_var('target_chunk') as Vector2i
	target_local_position = blackboard.get_var('target_pos') as Vector2


# Called each time this task is exited.
func _exit() -> void:
	pass


func _tick_loaded(_delta: float) -> Status:
	# Get ref to spaceship controller
	if !is_instance_valid(_ship_ctr):
		_ship_ctr = get_ship_controller()

	# todo - Fail if target is unreachable

	# Calculate direction to target
	var ship := get_ship()

	var ship_c_pos := ship.get_chunk()
	var ship_loc_pos := ship.get_local_position()

	var steer_towards_direction := SpaceUtils.get_interstellar_direction(
		ship_c_pos,
		ship_loc_pos,
		target_chunk_position,
		target_local_position
	)

	var distance_to_target := steer_towards_direction.length()

	# End if target reached
	if distance_to_target <= target_reached_distance_treshold:
		_ship_ctr.apply_input(
			0.0,
			0.0,
			false,
			SpaceShipController.SteeringMode.STEER_TOWARDS_DIRECTION,
			Vector2.ZERO,
			steer_towards_direction
		)
		return SUCCESS

	# Use brakes (negative thrust) when close to target
	var travel_direction := steer_towards_direction.normalized()
	var approach_speed := maxf(_ship_ctr.linear_velocity.dot(travel_direction), 0.0)
	var braking_acceleration := _ship_ctr.backward_thruster_force / maxf(_ship_ctr.mass, 0.001)
	var stopping_distance := approach_speed * 0.5 + approach_speed * approach_speed / (2.0 * maxf(braking_acceleration, 0.001))
	var thrust_input := -0.5 if distance_to_target <= stopping_distance else 0.5

	# Ease forward thrust near the target while there is room to accelerate.
	var thrust_factor := smoothstep(
		target_reached_distance_treshold,
		thrust_ease_distance,
		distance_to_target
	)
	
	if thrust_input > 0.0:
		thrust_input *= thrust_factor

	# Move ship
	_ship_ctr.apply_input(
		thrust_input,
		0.0,
		false,
		SpaceShipController.SteeringMode.STEER_TOWARDS_DIRECTION,
		Vector2.ZERO,
		steer_towards_direction
	)

	return RUNNING


func _tick_virtualized(_delta: float) -> Status:
	return RUNNING
