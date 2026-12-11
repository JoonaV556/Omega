extends Node

@export var player_ctr: SpaceShipController

func _ready() -> void:
	
	var ship := SpaceShip.new()
	ship.position_tracker.set_position(
		Vector2i(998, 1000), 
		Vector2(SpaceGlobals.chunk_size_pixels / 2.0)
		)

	SpaceshipManager.register_ship(ship)


	# Test virtualized behavior trees on ships
	var bt_res: BehaviorTree = load("res://Code/Space/limboai_behavior_trees/bt_waypoint_test.tres")
	var ship_b := SpaceShip.new()
	ship_b.bt_resource = bt_res
	ship_b.name = "wp test"

	# Set initial position
	ship_b.position_tracker.set_position(Vector2i(998, 999), Vector2(1000, 1000))

	# Register
	SpaceshipManager.register_ship(ship_b)

	# visualize ship position
	#var viz := ShipPositionVisualizer.new()
	#viz.ship = ship_b
	#
	#get_tree().current_scene.call_deferred("add_child", viz)

	
