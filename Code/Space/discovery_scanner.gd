class_name DiscoveryScanner
extends ShipModule


## Simplified discovery scanner for virtualized discovery scans. Scans all bodies found in the chunk the ship is in.


signal on_scanned(body_id: Vector3i)
signal on_chunk_scanned(chunk: Vector2i)


func scan():
    if !ship:
        return
    
    var coords := ship.get_chunk()

    # query chunk bodies & scan them
    var chunk := SpaceChunkGenerator.instance.get_chunk(coords)

    var c_bodies := chunk.bodies_root.get_bodies_in_hierarchy()

    for b in c_bodies:
        on_scanned.emit(b)
        print("virtual d scanner scanned body: " % [b.name])

    on_chunk_scanned.emit(chunk.coordinates)