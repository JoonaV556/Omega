class_name ShipInstanceProxy
extends Node

## Acts as a bridge between loaded ship nodes and the virtual SpaceShip instance of the parent SpaceshipController

func get_ship_instance() -> SpaceShip:
	var ctr := get_parent() as SpaceShipController

	if !ctr:
		return null

	var ins := SpaceshipManager.get_ship(ctr.ship_id)

	return ins

## returns return value of function call, probably null otherwise
func call_func_on_module(
	func_param: Variant,
	module_name: StringName, 
	function_name: StringName,
	) -> Variant:

	var shp := get_ship_instance()

	if !shp:
		return false

	var mod := shp.get_module(module_name) as ShipModule

	if !mod:
		return false

	return mod.call(function_name, func_param)
