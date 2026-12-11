extends Node


func add_discovery_agent(ship: SpaceShip):
	ship.add_module(DiscoveryAgent.new())
