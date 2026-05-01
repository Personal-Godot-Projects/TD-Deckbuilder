extends Node2D
class_name EnemyContainer


func add_enemy(enemy: EnemyBase) -> void:
	add_child(enemy)


func remove_enemy(enemy: EnemyBase) -> void:
	if !get_children().has(enemy):
		return
	
	remove_child(enemy)
