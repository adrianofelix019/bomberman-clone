extends StaticBody2D


const CLOSED_DOOR_TEXTURE := preload("res://assets/temp/porta-magica/closed-door.png")
const OPEN_DOOR_TEXTURE := preload("res://assets/temp/porta-magica/porta-magica.png")

@onready var blocker: CollisionShape2D = $CollisionShape2D
@onready var entrance: Area2D = $Entrance
@onready var sprite: Sprite2D = $Sprite2D

var is_locked := false


func _ready() -> void:
	sprite.texture = CLOSED_DOOR_TEXTURE
	set_process(false)


func reveal() -> void:
	visible = true
	is_locked = not get_tree().get_nodes_in_group("enemies").is_empty()
	_apply_lock_state()
	set_process(is_locked)


func _process(_delta: float) -> void:
	if is_locked and get_tree().get_nodes_in_group("enemies").is_empty():
		is_locked = false
		_apply_lock_state()
		set_process(false)


func _apply_lock_state() -> void:
	blocker.set_deferred("disabled", not is_locked)
	entrance.set_deferred("monitoring", not is_locked)
	sprite.texture = CLOSED_DOOR_TEXTURE if is_locked else OPEN_DOOR_TEXTURE


func _on_entrance_body_entered(body: Node2D) -> void:
	if is_locked or not body.is_in_group("player"):
		return

	get_tree().change_scene_to_file("res://scenes/level_transition.tscn")
