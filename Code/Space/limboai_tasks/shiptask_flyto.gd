@tool
extends SpaceshipTask
## ShiptaskFlyto_gd


@export var target_chunk_var: StringName = &"target_chunk"
@export var target_pos_var: StringName = &"target_pos"

var target_chunk_position: Vector2i

var target_local_position: Vector2

var target_reached_distance_treshold: float = 10.0

@export var thrust_ease_distance: float = 500.0

const VELOCITY_RESPONSE_TIME := 0.5
const ARRIVAL_SPEED_THRESHOLD := 8.0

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
	if _has_arrived(distance_to_target):
		_apply_flight_input(Vector2.ZERO, steer_towards_direction)
		return SUCCESS

	# Move ship towards target
	var thruster_inputs := _get_velocity_control_inputs(
		steer_towards_direction,
		distance_to_target
	)

	_apply_flight_input(thruster_inputs, steer_towards_direction)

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

	if !ship.fuel_storage.has_fuel():
		return RUNNING

	ship.position_tracker.move(target_dir.normalized() * move_amnt)

	return RUNNING


func _get_target_chunk() -> Vector2i:
	return blackboard.get_var(target_chunk_var, Vector2i.MAX)


func _get_target_pos() -> Vector2:
	return blackboard.get_var(target_pos_var, Vector2.INF)


func _has_arrived(distance_to_target: float) -> bool:
	return (
		distance_to_target <= target_reached_distance_treshold
		and _ship_ctr.linear_velocity.length() <= ARRIVAL_SPEED_THRESHOLD
	)


func _get_velocity_control_inputs(target_direction: Vector2, distance_to_target: float) -> Vector2:
	var desired_velocity := _get_desired_velocity(target_direction, distance_to_target)
	var desired_acceleration := (
		desired_velocity - _ship_ctr.linear_velocity
	) / VELOCITY_RESPONSE_TIME
	var forward := Vector2.UP.rotated(_ship_ctr.global_rotation)
	var right := Vector2.RIGHT.rotated(_ship_ctr.global_rotation)
	var forward_acceleration := desired_acceleration.dot(forward)
	var strafe_acceleration := desired_acceleration.dot(right)
	var forward_force := (
		_ship_ctr.forward_thruster_force
		if forward_acceleration >= 0.0
		else _ship_ctr.backward_thruster_force
	)
	var thrust_input := (
		forward_acceleration * _ship_ctr.mass / forward_force
		if forward_force > 0.0
		else 0.0
	)
	var strafe_input := (
		strafe_acceleration * _ship_ctr.mass / _ship_ctr.strafing_thruster_force
		if _ship_ctr.strafing_thruster_force > 0.0
		else 0.0
	)
	return Vector2(thrust_input, strafe_input)


func _get_desired_velocity(target_direction: Vector2, distance_to_target: float) -> Vector2:
	var travel_direction := target_direction.normalized()
	var braking_acceleration := _get_braking_acceleration(travel_direction)
	var approach_speed := maxf(_ship_ctr.linear_velocity.dot(travel_direction), 0.0)
	var distance_after_response := maxf(
		distance_to_target - approach_speed * VELOCITY_RESPONSE_TIME,
		0.0
	)
	var desired_speed := minf(
		_ship_ctr.max_speed * 16.0,
		sqrt(2.0 * braking_acceleration * distance_after_response)
	)
	return travel_direction * desired_speed


func _get_braking_acceleration(travel_direction: Vector2) -> float:
	var forward := Vector2.UP.rotated(_ship_ctr.global_rotation)
	var right := Vector2.RIGHT.rotated(_ship_ctr.global_rotation)
	var reverse_direction := -travel_direction
	var forward_brake_projection := reverse_direction.dot(forward)
	var strafe_brake_projection := reverse_direction.dot(right)
	var forward_brake_force := (
		_ship_ctr.forward_thruster_force
		if forward_brake_projection >= 0.0
		else _ship_ctr.backward_thruster_force
	)
	return (
		absf(forward_brake_projection) * forward_brake_force
		+ absf(strafe_brake_projection) * _ship_ctr.strafing_thruster_force
	) / maxf(_ship_ctr.mass, 0.001)


func _apply_flight_input(thruster_inputs: Vector2, target_direction: Vector2) -> void:
	_ship_ctr.apply_input(
		thruster_inputs.x,
		thruster_inputs.y,
		false,
		SpaceShipController.SteeringMode.STEER_TOWARDS_DIRECTION,
		Vector2.ZERO,
		target_direction
	)
