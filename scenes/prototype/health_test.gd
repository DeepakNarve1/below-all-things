
extends Node


@export var damage_amount: int = 25
@export var healing_amount: int = 15

@onready var _health: HealthComponent = (
	$"../Player/HealthComponent"
)


func _ready() -> void:
	_health.health_changed.connect(
		_on_health_changed
	)

	_health.damaged.connect(
		_on_damaged
	)

	_health.healed.connect(
		_on_healed
	)

	_health.died.connect(
		_on_died
	)

	print("--- HEALTH TEST READY ---")
	print("F1: Apply damage")
	print("F2: Heal")
	print("F3: Apply lethal damage")
	print("F4: Print health state")
	print("F7: Test invalid values")

	_print_health_state()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	match event.physical_keycode:
		KEY_F1:
			_health.take_damage(damage_amount)

		KEY_F2:
			_health.heal(healing_amount)

		KEY_F3:
			_health.take_damage(
				_health.get_current_health() + 100
			)

		KEY_F4:
			_print_health_state()

		KEY_F7:
			_test_invalid_values()

		_:
			return

	get_viewport().set_input_as_handled()


func _on_health_changed(
	current: int,
	maximum: int
) -> void:
	print("Health: ", current, " / ", maximum)


func _on_damaged(amount: int) -> void:
	print("Damage received: ", amount)


func _on_healed(amount: int) -> void:
	print("Health restored: ", amount)


func _on_died() -> void:
	print("DEATH SIGNAL RECEIVED")


func _print_health_state() -> void:
	print(
		"Current health: ",
		_health.get_current_health()
	)

	print(
		"Maximum health: ",
		_health.get_max_health()
	)

	print(
		"Health ratio: ",
		_health.get_health_ratio()
	)

	print(
		"Is dead: ",
		_health.is_dead()
	)


func _test_invalid_values() -> void:
	var before: int = _health.get_current_health()

	var negative_damage: int = _health.take_damage(-10)
	var zero_damage: int = _health.take_damage(0)

	var negative_healing: int = _health.heal(-10)
	var zero_healing: int = _health.heal(0)

	var passed: bool = (
		negative_damage == 0
		and zero_damage == 0
		and negative_healing == 0
		and zero_healing == 0
		and _health.get_current_health() == before
	)

	if passed:
		print("INVALID VALUE TEST: PASS")
	else:
		push_error("INVALID VALUE TEST: FAIL")
