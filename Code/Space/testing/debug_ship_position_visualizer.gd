class_name ShipPositionVisualizer
extends StellarPositionVisualizer


var ship: SpaceShip


func _process(delta: float) -> void:
    if !ship:
        return

    stellar_chunk_coords = ship.get_chunk()
    stellar_pos_coords = ship.get_local_position()

    super._process(delta)