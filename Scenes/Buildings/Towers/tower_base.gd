extends BuildingBase
class_name TowerBase

#@export var damage: int = 1
@export var bullet_id: int = 0
@export var cooldown_timer: Timer
@export var refresh: Timer
@export_range(1.0, 6.0, 0.5) var cooldown: float = 2

var data: TowerData

var bullet_pool: BulletPool
var enemy_list: Array[EnemyBase]


func init() -> void:
	super()
	data = data_res.duplicate()
	cooldown_timer.wait_time = cooldown
	refresh.start()


func get_building_info() -> Dictionary:
	return {
		"Name": data.building_type,
		"Range": data.tower_range,
		"CabCap": data.cable_output_capacity,
		"Description": data.description,
		"Damage": data.damage
	}


func _on_refresh_timeout() -> void:
	if scan_for_enemis():
		fire()
	else:
		refresh.start()


func _on_cooldown_timeout() -> bool:
	refresh.start()
	cooldown_timer.stop()
	return true


func scan_for_enemis() -> bool:
	set_target_enemy_list()
	
	if enemy_list.is_empty():
		return false
	
	return true


func fire() -> void:
	cooldown_timer.start()


func reload() -> void:
	pass


func set_target_enemy_list() -> void:
	enemy_list.clear()
	
	for tile_position in tiles_in_range_pos:
		var tile = TileManager.get_tile(tile_position)
		
		if tile:
			var enemies = tile.get_enemies_on_tile()
			for enemy in enemies:
				if !enemy.state_machine.dead_state.is_connected("dead", Callable(self, "remove_dead_enemy")):
					enemy.state_machine.dead_state.connect("dead", Callable(self, "remove_dead_enemy"))
				enemy_list.append(enemy)


func remove_dead_enemy(enemy: EnemyBase) -> void:
	if enemy_list.has(enemy):
		enemy_list.erase(enemy)


func get_random_enemy() -> EnemyBase:
	set_target_enemy_list()
	var enemy: EnemyBase = null
	
	while !enemy_list.is_empty():
		var i = randi_range(0, enemy_list.size() - 1)
		if !is_instance_valid(enemy_list[i]) or enemy_list[i].is_dead:
			enemy_list.remove_at(i)
			enemy = null
			continue
		
		else: 
			enemy = enemy_list[i]
			break
	
	return enemy


func set_bullet_pool(bullet_pool_arg: BulletPool) -> void:
	bullet_pool = bullet_pool_arg


func _on_sprite_2d_animation_finished() -> void:
	sprite.play("Idle")
	cable_cover.play("Idle")


func knock_up(target: EnemyBase) -> void:
	var stacks = cable_manager.get_inherited_stacks(self, cable_manager.power.KNOCK_UP)
	if stacks <= 0:
		return
	
	var proc_chance = (proc_scaling.get_proc_chance(stacks, proc_scaling.power.KNOCK_UP) / 100.0)
	if randf() > proc_chance:
		return
	
	var enemy_tile_pos = TileManager.get_tile_pos_from_local(cable_manager.to_local(target.global_position))
	var tile = TileManager.get_tile(enemy_tile_pos)
	
	if tile is TileBase and !tile.tile_is_occupied_p():
		tile.quake(floor(data.damage / 2.0))


func mini_orb(targets: Array[EnemyBase]) -> void:
	var stacks = cable_manager.get_inherited_stacks(self, cable_manager.power.LASER_ORB)
	if stacks <= 0:
		return
	
	var proc_chance = (proc_scaling.get_proc_chance(stacks, proc_scaling.power.LASER_ORB) / 100.0)
	
	for enemy in targets:
		if !enemy or enemy.is_dead:
			continue
		if randf() > proc_chance:
			return
		bullet_pool.request_mini_orb(self, floor(data.damage / 3.0), enemy)


func multi_hit_check() -> bool:
	var stacks = cable_manager.get_inherited_stacks(self, cable_manager.power.MULTI_HIT)
	if stacks <= 0:
		return false
	
	var proc_chance = (proc_scaling.get_proc_chance(stacks, proc_scaling.power.MULTI_HIT) / 100.0)
	if randf() > proc_chance:
		return false
	
	return true


func mini_sword(targets: Array[EnemyBase]) -> void:
	var stacks = cable_manager.get_inherited_stacks(self, cable_manager.power.EXECUTION)
	if stacks <= 0:
		return
	
	var proc_chance = (proc_scaling.get_proc_chance(stacks, proc_scaling.power.EXECUTION) / 100.0)
	
	for enemy in targets:
		if !enemy or enemy.is_dead:
			continue
		if randf() > proc_chance:
			return
		bullet_pool.request_mini_sword(self, data.damage, enemy)
