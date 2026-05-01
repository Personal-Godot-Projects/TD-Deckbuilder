extends Node2D
class_name MapBase

signal init_complete

@export var ground_tile_layer: TileMapLayer
@export var navigation_region_2d: NavigationRegion2D
@export var enemy_spawn_timer: Timer

const wave_base_path: String = "res://Resources/Waves/wave_"

var wave_is_active: bool = false
var spawned_enemies: Array[EnemyBase]

var enemy_spawners: Array
var next_spawner_i: int = 0
var current_wave_i: int = 0
var current_wave: WaveBase

var disrupted_lvl: int = 0

const BRUISER_SLIME = preload("res://Scenes/Enemies/viking_slime.tscn")
const DISRUPTED_1_MAX_COUNT: int = 3
var disrupted_1_count: int = 0

const DISRUPTED_2_BONUS_STATS = {
	"Health": 3,
	"Damage": 1,
	"Speed": 5
}

var bonus_stats: Dictionary = {
	"Health": 0,
	"Damage": 0,
	"Speed": 0
}


func _ready() -> void:
	Initializer.map = self
	UIHandler.current_map = self
	await Initializer.init_map
	
	TileManager.tile_map_layer = ground_tile_layer
	TileManager.nav_region = navigation_region_2d
	enemy_spawners = get_tree().get_nodes_in_group("EnemySpawners")
	
	await get_tree().process_frame
	emit_signal("init_complete")
	
	await Initializer.game_init_complete
	navigation_region_2d.bake_navigation_polygon()

#Real function
#func next_wave() -> void:
	#wave_is_active = true
	#
	#var next_wave_i = current_wave_i + 1
	#var path_ending = str(next_wave_i) + ".tres"
	#current_wave = load_wave(path_ending)
	#start_timer()

#Test function, repeats wave 1
func next_wave() -> void:
	wave_is_active = true
	
	var next_wave_i = 1
	var path_ending = str(next_wave_i) + ".tres"
	current_wave = load_wave(path_ending)
	start_timer()


func repeat_wave() -> void:
	#When toggling repeat - let wave run without loading it again
	if wave_is_active:
		return
	
	wave_is_active = true
	
	var path_ending = str(current_wave_i if current_wave_i > 0 else 1) + ".tres"
	current_wave = load_wave(path_ending)
	start_timer()


func load_wave(path_ending: String) -> WaveBase:
	var res = load(wave_base_path + path_ending).duplicate()
	return res


func start_timer() -> void:
	var time = current_wave.get_next_respawn_time()
	bonus_stats = {"Health": 0, "Damage": 0, "Speed": 0}
	if time:
		enemy_spawn_timer.start(time)


func _on_enemy_spawn_timer_timeout() -> void:
	if current_wave.all_enemies_spawned_p():
		return
	
	var enemy_res = current_wave.get_enemy()
	if enemy_res:
		handle_extra_enemies()
		spawn_enemy(enemy_res)
		next_spawner_i = next_spawner_i + 1 if next_spawner_i + 1 < enemy_spawners.size() else 0
		start_timer()


func handle_extra_enemies() -> void:
	if disrupted_lvl >= 2:
		disrupted_lvl_2()
	if disrupted_lvl >= 1:
		disrupted_lvl_1()


func disrupted_lvl_1() -> void:
	disrupted_1_count += 1
	if disrupted_1_count == DISRUPTED_1_MAX_COUNT:
		disrupted_1_count = 0
		spawn_enemy(BRUISER_SLIME.duplicate())


func disrupted_lvl_2() -> void:
	bonus_stats = DISRUPTED_2_BONUS_STATS


func spawn_enemy(enemy_res: PackedScene) -> void:
	var spawner: EnemySpawner = enemy_spawners[next_spawner_i]
	var enemy = spawner.spawn_enemy(enemy_res, bonus_stats)
	Helpers.append_uinque(spawned_enemies, enemy)
	enemy.state_machine.dead_state.connect("dead", Callable(self, "remove_dead_enemy"))


func remove_dead_enemy(enemy: EnemyBase) -> void:
	if !spawned_enemies.has(enemy):
		return
	
	spawned_enemies.erase(enemy)
	#if disrupted_lvl...:
		#spawn avenger slime, add to spawned enemies etc
	
	if current_wave.all_enemies_spawned_p() and spawned_enemies.is_empty():
		wave_completed()


func wave_completed() -> void:
	wave_is_active = false
	UIHandler.wave_ended()


func increment_wave() -> void:
	current_wave_i += 1
