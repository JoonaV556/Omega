class_name EmpireBrain
extends ThrottledObject


var scouted_chunks: Dictionary[Vector2i, bool] = {}

var owned_chunks: Array[Vector2i]

var scouting_module: ScoutingModule

var _command_modules: Array[CommandModule]


func _init() -> void:
    owned_chunks = []

    _command_modules = []

    var sm := ScoutingModule.new()
    scouting_module = sm
    add_module(sm)


func _throttled_update(delta: float) -> void:
    for mod in _command_modules:
        mod._update(delta)


func add_module(mod: CommandModule):
    _command_modules.append(mod)
    mod.brain = self


func share_discovered_chunk(c: Vector2i):
    if scouted_chunks.has(c):
        return

    scouted_chunks[c] = true


func get_scouted_chunks() -> Array[Vector2i]:
    return scouted_chunks.keys().duplicate()


func is_scouted(chunk_coordinate: Vector2i) -> bool:
    return scouted_chunks.has(chunk_coordinate)