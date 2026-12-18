class_name CommandMission
extends RefCounted

signal on_complete(result: CommandMission.Result)

enum Result {
    SUCCESS = 0,
    FAILURE = 1,
    ACTIVE = 2,
}

var ship: SpaceShip

var is_complete: bool = false


func _init(_ship: SpaceShip) -> void:
    ship = _ship


func complete(result: CommandMission.Result):
    is_complete = true
    on_complete.emit(result)