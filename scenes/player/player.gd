
extends CharacterBody2D

@export_group("Horizontal Movement")
## Maximum horizontal movement speed in pixels per second.
@export var move_speed: float = 320.0

@export_group("Vertical Movement")
## Downward acceleration in pixels per second squared.
@export var gravity: float = 1600.0

## Initial upward velocity when jumping.
@export var jump_velocity: float = -880.0

## Maximum downward velocity.
@export var max_fall_speed: float = 1200.0


func _physics_process(delta: float) -> void:
	_handle_gravity(delta)
	_handle_jump()
	_handle_horizontal_movement()

	move_and_slide()


func _handle_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(
			velocity.y + gravity * delta,
			max_fall_speed
		)


func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity


func _handle_horizontal_movement() -> void:
	var direction: float = Input.get_axis(
		"move_left",
        "move_right"
	)

	velocity.x = direction * move_speed
