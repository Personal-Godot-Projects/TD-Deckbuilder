extends EnemyState
class_name HurtState

@export var idle_state: IdleState
@export var walk_state: WalkState


func enter() -> void:
	super()
	handle_hurt()


func exit() -> void:
	super()


func process_physics(_delta: float) -> EnemyState:
	if next_state:
		return next_state
	
	return null


func animation_finished() -> void:
	if parent.target and check_distance_to_target():
		next_state = walk_state
	else:
		next_state = idle_state


func hurt() -> void:
	handle_hurt()


func check_distance_to_target() -> bool:
	var diff = parent.global_position - parent.target.global_position
	diff.y *= 2.0
	return diff.length() > 30
