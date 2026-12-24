class_name ThrusterSfxController
extends Node2D

var _start_player: AudioStreamPlayer2D

var _loop_player: AudioStreamPlayer2D

var _thruster_active: bool = false


func _ready() -> void:
	_update_node_refs()

	_start_player.finished.connect(_on_start_ended)


func _update_node_refs() -> void:
	if !_start_player:
		_start_player = get_node("%AudioStreamPlayer2D - start") as AudioStreamPlayer2D

	if !_loop_player:
		_loop_player = get_node("%AudioStreamPlayer2D - loop") as AudioStreamPlayer2D


func _on_start_ended():
	_update_node_refs()

	if _thruster_active:
		_loop_player.seek(0.0)
		_loop_player.play()


func start_thruster_sfx() -> void:
	_update_node_refs()

	_thruster_active = true

	if _start_player:
		_start_player.seek(0.0)
		_start_player.play()
	

func stop_thruster_sfx() -> void:
	_update_node_refs()

	_thruster_active = false

	if _start_player:
		_start_player.stop()
		_start_player.seek(0.0)

	if _loop_player:
		_loop_player.stop()
		_loop_player.seek(0.0)
	
