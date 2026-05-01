extends EnemyState
class_name AttackState

@export var idle_state: IdleState
@export var attack_cooldown: Timer

var tween: Tween


func enter() -> void:
	#Re-Add super if I make a Attack animation
	#super()
	next_state = null
	_on_attack_cooldown_timeout()


func exit() -> void:
	if tween:
		tween.kill()
	attack_cooldown.stop()
	super()


func process_physics(_delta: float) -> EnemyState:
	if next_state:
		return next_state
	
	return null


func _on_attack_cooldown_timeout() -> void:
	attack()
	attack_cooldown.start()


func hurt() -> void:
	handle_hurt()


func attack() -> void:
	if parent.target.is_dead:
		next_state = idle_state
		return
	
	if !parent.target:
		next_state = idle_state
	var start_pos = parent.global_position
	var to = parent.target.global_position
	var dir = (to - parent.global_position).normalized()
	to = to - dir * 6
	
	parent.main_sprite.play("Walk")
	parent.hat_sprite.play("Walk")
	tween = create_tween()
	tween.tween_property(parent, "global_position", to, 0.3)
	tween.tween_property(parent, "global_position", start_pos, 0.3)
	
	parent.target.take_damage(parent.stats.scaled_damage)
	
	await tween.finished
	parent.main_sprite.play("Idle")
	parent.hat_sprite.play("Idle")
