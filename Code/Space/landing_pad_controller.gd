class_name LandingPadController2D
extends Area2D


var landed: SpaceShipController


func try_land(ship_ctr: SpaceShipController) -> bool:
    if !overlaps_body(ship_ctr):
        return false

    # Disable ship input so landing can take control
    ship_ctr.disable_input()

    # Disable collision to avoid physics issues
    ship_ctr.freeze = true
    
    # Move to pad centre
    var land_tween := get_tree().create_tween()
    land_tween.set_parallel()
    land_tween.tween_property(ship_ctr, "global_position", self.global_position, 2.0)
    land_tween.tween_property(ship_ctr, "global_rotation_degrees", 0.0, 2.0)

    landed = ship_ctr

    return true


func try_takeoff(ship_ctr: SpaceShipController) -> bool:
    if !landed:
        return false

    if landed != ship_ctr:
        return false

    ship_ctr.enable_input()

    ship_ctr.freeze = false

    landed = null

    return true
