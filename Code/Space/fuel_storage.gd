class_name FuelStorage
extends ShipModule


## Current fuel in liters
var fuel: float = 0.0

## Max fuel in liters
var max_fuel: float = 800.0


func _init() -> void:
    fill()


func fill():
    fuel = max_fuel


func burn(amnt: float):
    fuel = clampf(fuel - amnt, 0.0, max_fuel)


func has_fuel() -> bool:
    return fuel > 0.0


func get_fuel_percentage() -> float:
    return snappedf((fuel / max_fuel) * 100.0, 0.1)

