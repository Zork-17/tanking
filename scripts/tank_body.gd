class_name TankBody
extends CharacterBody2D

@export var max_speed := 800.0
@export var turn_speed := 50
@export var fire_cooldown := 0.0
@export var bullet_scene: PackedScene

@onready var muzzle: Marker2D = $Muzzle

var move_input := Vector2.ZERO   # like a stick: direction = where to go, length = how hard
var _cooldown := 0.0

func _physics_process(delta: float) -> void:
	_cooldown = clampf(_cooldown - delta, 0.0, fire_cooldown)

	if move_input.length() > 0.0:
		var target_angle := move_input.angle() + PI / 2
		rotation = rotate_toward(rotation, target_angle, turn_speed * delta)
		velocity = Vector2.UP.rotated(rotation) * move_input.length() * max_speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()

func shoot() -> void:
	if bullet_scene == null:
		return
	if _cooldown > 0.0:
		return
	_cooldown = fire_cooldown
	var bullet := bullet_scene.instantiate()
	bullet.direction = Vector2.UP.rotated(rotation)
	bullet.shooter = self          # <-- new
	get_parent().add_child(bullet)
	bullet.global_position = muzzle.global_position
	bullet.add_collision_exception_with(self)
