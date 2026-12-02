
extends CharacterBody2D


# ==================================================
# EXPORTED PARAMETERS
# ==================================================

@export_group("Horizontal Movement")

@export var move_speed: float = 320.0
@export var ground_acceleration: float = 2400.0
@export var ground_deceleration: float = 3200.0
@export var air_acceleration: float = 1400.0
@export var air_deceleration: float = 1000.0


@export_group("Vertical Movement")

@export var gravity: float = 1600.0
@export var jump_velocity: float = -880.0
@export var max_fall_speed: float = 1200.0


@export_group("Jump Forgiveness")

@export var coyote_time: float = 0.10
@export var jump_buffer_time: float = 0.12


@export_group("Jump Control")

@export_range(0.0, 1.0, 0.05)
var jump_cut_multiplier: float = 0.45


# ==================================================
# NODE REFERENCES
# ==================================================

@onready var _visuals: Node2D = $Visuals


# ==================================================
# PLAYER STATE
# ==================================================

var facing_direction: int = 1

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _jump_cut_available: bool = false


# ==================================================
# INITIALIZATION
# ==================================================

func _ready() -> void:
	_update_visual_direction()


# ==================================================
# PHYSICS UPDATE
# ==================================================

func _physics_process(delta: float) -> void:
	var direction: float = Input.get_axis(
		"move_left",
        "move_right"
	)

	_update_jump_timers(delta)
	_handle_gravity(delta)
	_handle_jump()
	_handle_jump_cut()

	_handle_facing_direction(direction)
	_handle_horizontal_movement(direction, delta)

	move_and_slide()


# ==================================================
# FACING DIRECTION
# ==================================================

func _handle_facing_direction(direction: float) -> void:
	if is_zero_approx(direction):
		return

	var new_direction: int = 1 if direction > 0.0 else -1

	if new_direction == facing_direction:
		return

	facing_direction = new_direction

	_update_visual_direction()


func _update_visual_direction() -> void:
	_visuals.transform = Transform2D(
		Vector2(float(facing_direction), 0.0),
		Vector2(0.0, 1.0),
		_visuals.position
	)


# ==================================================
# JUMP FORGIVENESS
# ==================================================

func _update_jump_timers(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = coyote_time
		_jump_cut_available = false
	else:
		_coyote_timer = maxf(
			_coyote_timer - delta,
			0.0
		)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer = maxf(
			_jump_buffer_timer - delta,
			0.0
		)


# ==================================================
# GRAVITY
# ==================================================

func _handle_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(
			velocity.y + gravity * delta,
			max_fall_speed
		)


# ==================================================
# JUMPING
# ==================================================

func _handle_jump() -> void:
	var can_jump: bool = (
		is_on_floor()
		or _coyote_timer > 0.0
	)

	var jump_requested: bool = (
		Input.is_action_just_pressed("jump")
		or _jump_buffer_timer > 0.0
	)

	if jump_requested and can_jump:
		velocity.y = jump_velocity

		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_jump_cut_available = true


# ==================================================
# VARIABLE JUMP HEIGHT
# ==================================================

func _handle_jump_cut() -> void:
	if velocity.y >= 0.0:
		_jump_cut_available = false
		return

	if (
		_jump_cut_available
		and not Input.is_action_pressed("jump")
	):
		velocity.y *= jump_cut_multiplier
		_jump_cut_available = false


# ==================================================
# HORIZONTAL MOVEMENT
# ==================================================

func _handle_horizontal_movement(
	direction: float,
	delta: float
) -> void:
	var target_speed: float = direction * move_speed

	var grounded: bool = (
		is_on_floor()
		and velocity.y >= 0.0
	)

	var rate: float

	if not is_zero_approx(direction):
		rate = (
			ground_acceleration
			if grounded
			else air_acceleration
		)
	else:
		rate = (
			ground_deceleration
			if grounded
			else air_deceleration
		)

	velocity.x = move_toward(
		velocity.x,
		target_speed,
		rate * delta
	)
