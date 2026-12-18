class_name ShipPool
extends RefCounted


var free: Dictionary[SpaceShip, bool]

var reserved: Dictionary[SpaceShip, bool]


func _init() -> void:
    free = {}
    reserved = {}


func has_free_ships() -> bool:
    return !free.is_empty()


func add(ship: SpaceShip):
    var valid := !free.has(ship) and !reserved.has(ship)

    if valid:
        free[ship] = true


func take() -> SpaceShip:
    if free.is_empty():
        return null

    var s: SpaceShip = free.keys()[0]
    free.erase(s)

    reserved[s] = true

    return s


func return_back(ship: SpaceShip):
    var valid := !free.has(ship) and reserved.has(ship)

    if valid:
        free[ship] = true
        reserved.erase(ship)