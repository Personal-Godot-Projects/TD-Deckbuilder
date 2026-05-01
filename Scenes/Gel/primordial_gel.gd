extends CharacterBody2D
class_name PrimordialGel

@export var burst_particles: GPUParticles2D
@export var animated_sprite_2d: AnimatedSprite2D

const SPEED: float = 30
const MULTIPLIER: float = 1.05

var follow_mouse: bool = false
var current_speed: float = 0.0


func _ready() -> void:
	current_speed = SPEED


func _process(_delta: float) -> void:
	if !follow_mouse:
		return
	
	if global_position.distance_to(get_global_mouse_position()) < 5:
		burst_particles.emitting = true
		animated_sprite_2d.visible = false
		await get_tree().create_timer(0.4).timeout
		queue_free()
		return
	
	set_direction()
	move_and_slide()


func set_direction() -> void:
	var dir = global_position.direction_to(get_global_mouse_position())
	current_speed = current_speed * MULTIPLIER
	velocity = dir * current_speed


func _on_mouse_area_mouse_entered() -> void:
	follow_mouse = true
	z_index += 3
