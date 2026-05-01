extends Node2D
class_name MiniSword

@export var sprite_2d: AnimatedSprite2D

var tower: TowerBase
var damage: int
var parent: EnemyBase


func init(tower_arg: TowerBase, damage_arg: int, enemy: EnemyBase) -> void:
	tower = tower_arg
	damage = damage_arg
	parent = enemy
	sprite_2d.play("Idle")
	tween_charge()


func tween_charge() -> void:
	var tween = create_tween()
	tween.tween_property(self, "position:y", -10, 0.8).from(0)
	
	await tween.finished
	tween_attack()


func tween_attack() -> void:
	parent.stats.take_damage(calc_damage())
	var tween = create_tween()
	tween.tween_property(self, "position:y", 4, 0.1).from(-10)
	
	await tween.finished
	pierce()


func pierce() -> void:
	sprite_2d.play("Pierce")
	var tween = create_tween()
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.3).from(1.0).set_delay(0.5)
	
	await tween.finished
	
	if parent:
		parent.toggle_mini_sword(false)
	queue_free()


func calc_damage() -> int:
	var base_damage = damage
	var multiplier = parent.stats.get_missing_health_percentage()
	return base_damage * (multiplier * 10)
