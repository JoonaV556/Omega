class_name PlayerDocking2D
extends Node2D

signal on_landed
signal on_take_off

var landed_on: LandingPadController2D


func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("Interact"):

        var ship_ctr := get_parent() as SpaceShipController

        if !ship_ctr:
            return 

        # Takeoff
        if landed_on:
            if landed_on.try_takeoff(ship_ctr):
                landed_on = null
                on_take_off.emit()
                return

        # Land
        var p_state := get_world_2d().direct_space_state

        if !p_state:
            return

        var query_p := PhysicsShapeQueryParameters2D.new()

        var shape := CircleShape2D.new()
        shape.radius = 16.0
        query_p.shape = shape

        query_p.transform = Transform2D(Vector2.ZERO, Vector2.ZERO, ship_ctr.global_position)

        query_p.collide_with_areas = true

        var results := p_state.intersect_shape(query_p)

        for res: Dictionary in results:
            var l_pad := res["collider"] as LandingPadController2D

            if !l_pad:
                continue

            if l_pad.try_land(ship_ctr):
                landed_on = l_pad
                on_landed.emit()
                break