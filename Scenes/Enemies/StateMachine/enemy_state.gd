extends Node2D
class_name EnemyState

@export var animation_name: String

var parent: EnemyBase
var next_state: EnemyState


func enter() -> void:
	next_state = null
	parent.main_sprite.animation = animation_name
	parent.main_sprite.play()
	parent.hat_sprite.animation = animation_name
	parent.hat_sprite.play()


func exit() -> void:
	pass


func process_input(_event: InputEvent) -> EnemyState:
	return null


func animation_finished() -> void:
	pass


func process(_delta) -> void:
	pass


func process_physics(_delta: float) -> EnemyState:
	return null


func hurt() -> void:
	pass


func handle_hurt() -> void:
	parent.hit_splat.restart()
	
	if parent.hit_tween:
		return
	
	parent.hit_tween = create_tween()
	parent.hit_tween.tween_property(parent.main_sprite, "self_modulate:v", 1.0, 0.2).from(3.0)
	await parent.hit_tween.finished
	parent.hit_tween = null
