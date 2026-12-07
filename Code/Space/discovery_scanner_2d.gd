class_name DiscoveryScanner2D
extends Node2D


signal on_scanned(body_ids: Array[Vector3i])

@export var scan_cooldown_duration: float = 3.0

@export var scan_radius_pixels: float = 2500.0

var _secs_since_scan: float = 0.0


func _ready() -> void:
    _secs_since_scan = scan_cooldown_duration


func _process(delta: float) -> void:
    _secs_since_scan += delta

    if Input.is_action_just_pressed("DoDiscoveryScan") and _secs_since_scan >= scan_cooldown_duration:
        scan()


func scan():
    _secs_since_scan = 0.0

    var ss := get_world_2d().direct_space_state

    var query := PhysicsShapeQueryParameters2D.new()
    
    # Exclude self
    var ex := query.exclude
    var ship := get_parent() as SpaceShipController
    ex.append(ship.get_rid())
    query.exclude = ex

    var circle := CircleShape2D.new()
    circle.radius = scan_radius_pixels
    query.shape = circle

    query.transform = Transform2D(0.0, global_position)

    # Get orbital bodies in radius
    var result := ss.intersect_shape(query)

    var body_ids: Array[Vector3i] = []

    for res: Dictionary in result:
        var sos := res["collider"].get_parent() as StellarObjectSprite2D

        if sos: # Collider belongs to a Orbital body
            var id := SpaceUtils.get_stellar_body_id(
                sos.chunk,
                sos.object
            )

            body_ids.append(id)

            # print('scanned body %s with id %s' % [sos.object.name, id])

    on_scanned.emit(body_ids)
