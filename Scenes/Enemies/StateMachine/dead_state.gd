extends EnemyState
class_name DeadState

signal dead(enemy: EnemyBase)


func enter() -> void:
	super()
	var dead_tween = create_tween()
	dead_tween.tween_property(parent.main_sprite, "self_modulate:v", 15, 1).from(1.0)


func exit() -> void:
	super()


func animation_finished() -> void:
	emit_signal("dead", parent)
	GelGlobal.spawn_essence(global_position - Vector2(0, 8))
	parent.enemy_spawner.remove_enemy(parent)
	parent.queue_free()
