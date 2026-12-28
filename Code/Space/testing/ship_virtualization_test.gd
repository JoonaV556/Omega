extends Node

@export var star_scn: PackedScene

@export var star_parent: Node2D

@export var fuel_label: ShipInfoLabel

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

	# Test empire scouting expeditions
	var emp := EmpireBrain.new()
	
	var scout := SpaceShip.new()
	scout.position_tracker.set_position(Vector2i(1000, 1000), SpaceGlobals.chunk_size_pixels / 2.0)
	SpaceshipManager.register_ship(scout)

	# Share scout discoveries with empire 
	var dsc := DiscoveryScanner.new()
	scout.add_module(dsc)
	dsc.on_chunk_scanned.connect(emp.share_discovered_chunk)

	# Make scout ship available for scouting missions
	emp.scouting_module.ship_pool.add(scout)

	# Test star node
	# var star_pos := Vector2(-840.0, -1040.0)

	# var star_n := star_scn.instantiate() as Star2D

	# star_n.name = 'Test Star'

	# star_n.set_radius_pixels(16.0)
	# star_n.set_luminance_radius(2400.0)

	# star_parent.add_child(star_n)
	# star_n.global_position = star_pos

	


	
