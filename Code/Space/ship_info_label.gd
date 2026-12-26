class_name ShipInfoLabel
extends Label

@export var ship_id: int
@export var ship_ctr: SpaceShipController
@export var label_prefix_str: String = "Fuel: "
@export var label_suffix_str: String = " %"

var _ship: SpaceShip


func _process(delta: float) -> void:
    if !_ship:
        _ship = _get_ship_ref()

    if _ship:
        update_text(_ship)
    else:
        text = ""


func _get_ship_ref() -> SpaceShip:
    var id: int

    if ship_ctr:
        id = ship_ctr.ship_id
    else:
        id = ship_id
    
    var ship := SpaceshipManager.get_ship(ship_id)
    
    return ship


func update_text(ship: SpaceShip):
    pass