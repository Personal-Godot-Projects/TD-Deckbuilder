extends Node2D
class_name EnemyStats

var parent: EnemyBase

var max_health: int
var current_health: int
var scaled_damage: int


func init(base_healt: int, base_damage: int, parent_arg: EnemyBase) -> void:
	parent = parent_arg
	set_max_health(base_healt)
	set_scaled_damage(base_damage)


func set_max_health(base_healt: int) -> void:
	max_health = base_healt
	current_health = max_health


func set_scaled_damage(base_damage: int) -> void:
	scaled_damage = base_damage


func get_missing_health_percentage() -> float:
	var missing_health: float = max_health - current_health
	return missing_health / max_health


func take_damage(damage: int) -> void:
	current_health = clampi(current_health - damage, 0, max_health)
	
	if current_health == 0:
		parent.dead()
		return
	
	parent.hurt()


func deal_damage() -> int:
	return scaled_damage
