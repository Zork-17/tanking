extends CharacterBody2D

@export var speed := 1000.0
@export var max_bounces := 10
@export var direction := Vector2.UP
@export var damage := 34

var _bounces := 0
var shooter: Node2D = null

func _ready() -> void:
	add_to_group("bullets")

func _physics_process(delta: float) -> void:
	velocity = direction * speed
	var collision := move_and_collide(velocity * delta)
	if collision:
		var target := collision.get_collider() as Node
		var health := target.get_node_or_null("Health") as Health
		if health:
			health.take_damage(damage)
			queue_free()
		else:
			direction = direction.bounce(collision.get_normal())
			_bounces += 1
			# After the first bounce, ricochets can hit whoever fired them
			if shooter and is_instance_valid(shooter):
				remove_collision_exception_with(shooter)
			if _bounces > max_bounces:
				queue_free()
