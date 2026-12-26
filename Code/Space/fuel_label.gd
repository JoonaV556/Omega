class_name FuelLabel
extends ShipInfoLabel

func update_text(ship: SpaceShip):
    
    text = "%s%s%s" % [label_prefix_str, ship.fuel_storage.get_fuel_percentage(), label_suffix_str]