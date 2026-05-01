extends Resource
class_name WaveBase

@export var wave_n: int = 0
@export var enemies: Array[PackedScene]
@export var respawn_time: Array[float]


func get_enemy() -> PackedScene:
	return enemies.pop_back()


func get_next_respawn_time() -> float:
	if respawn_time.is_empty():
		return 0
	
	return respawn_time.pop_back()


func all_enemies_spawned_p() -> bool:
	return enemies.is_empty()
