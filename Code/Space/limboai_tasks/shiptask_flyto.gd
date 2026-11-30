@tool
extends SpaceshipTask
## ShiptaskFlyto_gd


@export var target_chunk_var: StringName = &"target_chunk"
@export var target_pos_var: StringName = &"target_pos"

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
		_get_target_chunk(),
		_get_target_pos()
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


func _tick_virtualized(delta: float) -> Status:
	# Estimate ship speed based on its max speed
	var ship := get_ship()
	var max_speed := ship.get_max_speed_pixels()
	var speed := max_speed * 0.4

	# Get direction to target
	var ship_c_pos := ship.get_chunk()
	var ship_loc_pos := ship.get_local_position()
	
	var target_dir := SpaceUtils.get_interstellar_direction(
		ship_c_pos,
		ship_loc_pos,
		_get_target_chunk(),
		_get_target_pos()
	)

	# todo - Fail if target is unreachable

	# End if close enough
	var distance_to_target := target_dir.length()
	if distance_to_target <= target_reached_distance_treshold:
		return SUCCESS

	# Fly towards target
	var move_amnt := clampf(speed * delta, 0.0, target_dir.length()) # Prevent overshooting target pos
	ship.position_tracker.move(target_dir.normalized() * move_amnt)

	return RUNNING


func _get_target_chunk() -> Vector2i:
	return blackboard.get_var(target_chunk_var, Vector2i.MAX)


func _get_target_pos() -> Vector2:
	return blackboard.get_var(target_pos_var, Vector2.INF)
