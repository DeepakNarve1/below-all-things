
class_name HealthComponent
extends Node


# ==================================================
# SIGNALS
# ==================================================

signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal healed(amount: int)
signal died


# ==================================================
# EXPORTED PARAMETERS
# ==================================================

@export_range(1, 100000, 1)
var max_health: int = 100


# ==================================================
# INTERNAL STATE
# ==================================================

var _current_health: int = 0
var _is_dead: bool = false


# ==================================================
# INITIALIZATION
# ==================================================

func _ready() -> void:
	max_health = maxi(max_health, 1)

	_current_health = max_health
	_is_dead = false

	health_changed.emit(
		_current_health,
		max_health
	)


# ==================================================
# DAMAGE
# ==================================================

func take_damage(amount: int) -> int:
	if _is_dead or amount <= 0:
		return 0

	var actual_damage: int = mini(
		amount,
		_current_health
	)

	_current_health -= actual_damage

	var lethal: bool = _current_health == 0

	if lethal:
		_is_dead = true

	health_changed.emit(
		_current_health,
		max_health
	)

	damaged.emit(actual_damage)

	if lethal:
		died.emit()

	return actual_damage


# ==================================================
# HEALING
# ==================================================

func heal(amount: int) -> int:
	if _is_dead or amount <= 0:
		return 0

	var missing_health: int = (
		max_health - _current_health
	)

	var actual_healing: int = mini(
		amount,
		missing_health
	)

	if actual_healing <= 0:
		return 0

	_current_health += actual_healing

	health_changed.emit(
		_current_health,
		max_health
	)

	healed.emit(actual_healing)

	return actual_healing


# ==================================================
# HEALTH QUERIES
# ==================================================

func get_current_health() -> int:
	return _current_health


func get_max_health() -> int:
	return max_health


func get_health_ratio() -> float:
	return float(_current_health) / float(max_health)


func is_dead() -> bool:
	return _is_dead
