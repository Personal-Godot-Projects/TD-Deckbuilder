extends Node2D
class_name EnemySpawner

@export var enemy_con: EnemyContainer
@export var spawn_points: Node2D
@export var animation_timer: Timer
@export var back: AnimatedSprite2D
@export var front: AnimatedSprite2D
@export_range(0.2, 5.0, 0.2) var respawn_time: float = 1.5
@export var spawn_timer: Timer


const NORMAL_SLIME = preload("res://Scenes/Enemies/base_enemy.tscn")

var spawns: Array[Vector2]


func _ready() -> void:
	await Initializer.game_init_complete
	
	
	for child in spawn_points.get_children():
		spawns.append(child.global_position)
	
	spawn_timer.wait_time = respawn_time
	var tile_pos = TileManager.get_tile_pos_from_local(position)
	TileManager.tile_set_occupied(tile_pos, true)


func _on_spawn_timer_timeout() -> void:
	#spawn_enemy()
	pass


#func spawn_enemy() -> void:
	#var new_enemy: EnemyBase = NORMAL_SLIME.instantiate()
	#new_enemy.global_position = spawns.pick_random()
	#new_enemy.init(self)
	#enemy_con.add_enemy(new_enemy)


func spawn_enemy(enemy_res: PackedScene, bonus_stats: Dictionary) -> EnemyBase:
	var new_enemy: EnemyBase = enemy_res.instantiate()
	new_enemy.global_position = spawns.pick_random()
	new_enemy.add_bonus_stats(bonus_stats)
	new_enemy.init(self)
	enemy_con.add_enemy(new_enemy)
	return new_enemy


func remove_enemy(enemy: EnemyBase) -> void:
	enemy_con.remove_enemy(enemy)


func _on_animation_timer_timeout() -> void:
	back.visible = true
	back.play("default")
	front.visible = true
	front.play("default")
	
	var tween = create_tween()
	tween.tween_property(back, "modulate:a", 0.0, 0.8).from(1.0)
	tween.parallel().tween_property(front, "modulate:a", 0.0, 0.8).from(1.0)


func _on_animation_animation_finished() -> void:
	animation_timer.start()
	back.visible = false
	front.visible = false
