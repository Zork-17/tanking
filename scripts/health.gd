class_name Health
extends Node

signal changed(current: int, maximum: int)
signal died

@export var max_health := 68
var current := 0

func _ready() -> void:
	current = max_health

func take_damage(amount: int) -> void:
	if current <= 0:
		return
	current = clampi(current - amount, 0, max_health)
	print(get_parent().name, " health: ", current)
	changed.emit(current, max_health)
	if current == 0:
		died.emit()
