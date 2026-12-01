
extends CharacterBody2D

## Maximum horizontal movement speed in pixels per second.
@export var move_speed: float = 320.0


func _physics_process(_delta: float) -> void:
	_handle_horizontal_movement()
	move_and_slide()


func _handle_horizontal_movement() -> void:
	var direction: float = Input.get_axis(
		"move_left",
        "move_right"
	)

	velocity.x = direction * move_speed
