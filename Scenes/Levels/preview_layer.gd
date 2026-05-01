extends Node2D
class_name PreviewLayer

@export var tile_map_layer: TileMapLayer
@export var buildings_layer: Node2D
@export var tile_overlay: Sprite2D
@export var bullet_pool: BulletPool
@export var cable_manager: CableManager

const VALID_TILE_COL = Color(0.0, 18.892, 0.0, 0.514)
const INVALID_TILE_COL = Color(18.892, 0.0, 0.0, 0.518)
const LASER_TOWER = preload("res://Scenes/Buildings/Towers/DeathLaserTower/death_laser_tower.tscn")
const BARRAGE_TOWER = preload("res://Scenes/Buildings/Towers/MissileBarrageTower/missile_barrage_tower.tscn")
const THUMPER_TOWER = preload("res://Scenes/Buildings/Towers/ThumperTower/thumper_tower.tscn")
const EXCALIBUR_TOWER = preload("res://Scenes/Buildings/Towers/Excalibur/excalibur_tower.tscn")
const HARVESTER_BASE = preload("res://Scenes/Buildings/Harvesters/NeoDrill/neo_drill.tscn")

var in_preview: bool = false
var preview_building: BuildingBase
var preview_tile_pos: Vector2i
var last_tile_pos: Vector2i = Vector2i.ZERO
var pos_valid: bool = false


func _ready() -> void:
	UIHandler.preview_layer = self


func _process(_delta: float) -> void:
	last_tile_pos = preview_tile_pos
	
	if in_preview:
		preview_building_position()
		
		#Previes range before choosing position
		if last_tile_pos != preview_tile_pos and pos_valid:
			preview_building_range()
			preview_building.set_tiles_in_range()
			proximity_check()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Left_Mouse") and in_preview and pos_valid:
		add_building_to_buildings()
	
	if event.is_action_pressed("Right_Mouse") and in_preview:
		clear_preview()
		cable_manager.remove_preview_cables()
		cable_manager.toggle_all_directions(false)
		UIHandler.card_aborted()


func action_pressed(building: BuildingBase) -> void:
	if in_preview:
		clear_preview()
	
	cable_manager.toggle_all_directions(true)
	init_preview(building)


func clear_preview() -> void:
	in_preview = false
	preview_building = null
	preview_tile_pos = Vector2i.ZERO
	tile_overlay.visible = false
	TileManager.clear_overlay()
	
	var children = get_children()
	for child in children:
		if child is not BuildingBase:
			continue
		
		remove_child(child)


func init_preview(building: BuildingBase) -> void:
	in_preview = true
	tile_overlay.visible = true
	preview_building = building
	preview_building.set_in_preview(true)
	add_child(preview_building)
	set_sprite_modulate(true)


func set_sprite_modulate(transparent: bool) -> void:
	if preview_building is TowerBase:
		preview_building.cable_cover.modulate.a = 0.0 if transparent else 1.0
		preview_building.sprite.modulate.a = 0.4 if transparent else 1.0
	else:
		preview_building.main_sprite.modulate.a = 0.4 if transparent else 1.0
		preview_building.cbl_cover.modulate.a = 0.0 if transparent else 1.0


func preview_building_position() -> void:
	var mouse_pos = get_local_mouse_position()
	preview_tile_pos = tile_map_layer.local_to_map(mouse_pos)
	var local_pos = tile_map_layer.map_to_local(preview_tile_pos)
	preview_building.position = local_pos
	tile_overlay.position = local_pos
	set_validated_state()


func preview_building_range(building: BuildingBase = preview_building, pos: Vector2i = preview_tile_pos) -> void:
	var range_tiles = TileManager.get_neighbouring_tiles(building.building_data.tower_range, pos)
	range_tiles.append(preview_tile_pos)
	TileManager.set_tile_range_overlay(range_tiles)


#In case I want to preview range of multiple buildings
#func preview_all_buildings_range() -> void:
	#var buildings = get_tree().get_nodes_in_group("Buildings")
	#for building: BuildingBase in buildings:
		#preview_building_range(building, building.tile_pos)


#Check if two buildings both are in each others range
func proximity_check() -> void:
	cable_manager.remove_preview_cables()
	cable_manager.reset_temp_network_element()
	preview_building.building_tooltip.reset()
	
	for building: BuildingBase in get_tree().get_nodes_in_group("Buildings"):
		if building == preview_building:
			continue
		if !preview_building.tiles_in_range_pos.has(building.tile_pos):
			continue
		if !building.tiles_in_range_pos.has(preview_building.tile_pos):
			continue
		if building.at_cable_capacity_p():
			continue
		
		#Both buildings are in range - create cable
		cable_manager.set_preview_cables(building, preview_building)


func add_building_to_buildings() -> void:
	set_sprite_modulate(false)
	preview_building.reparent(buildings_layer)
	TileManager.tile_set_occupied(preview_tile_pos, true)
	preview_building.init()
	preview_building.set_in_preview(false)
	preview_building.cable_manager = cable_manager
	TileManager.nav_region.bake_navigation_polygon()
	
	if preview_building is TowerBase:
		preview_building.set_bullet_pool(bullet_pool)
	
	if preview_building is HarvesterBase:
		preview_building.add_to_harvester_handler()
	
	cable_manager.set_cable(preview_building)
	UIHandler.building_placed()
	clear_preview()


func set_validated_state() -> void:
	if TileManager.tile_is_occupied_occupied_p(preview_tile_pos):
		preview_building.modulate.r = 255
		preview_building.building_tooltip.visible = false
		tile_overlay.modulate = INVALID_TILE_COL
		pos_valid = false
		TileManager.clear_overlay()
		cable_manager.remove_preview_cables()
	else:
		preview_building.modulate.r = 1
		preview_building.building_tooltip.visible = true
		tile_overlay.modulate = VALID_TILE_COL
		pos_valid = true
