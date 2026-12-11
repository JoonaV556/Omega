class_name DiscoveryAgent
extends ShipModule


var discovered_bodies: Dictionary[Vector3i, bool] = {}


func discover_body(body_id: Vector3i):
	discovered_bodies[body_id] = true
