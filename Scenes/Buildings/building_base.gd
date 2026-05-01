extends Node2D
class_name BuildingBase

@export var sprite: AnimatedSprite2D
@export var cable_cover: AnimatedSprite2D
@export var data_res: BuildingData
@export var cable_pos: Marker2D
@export var building_tooltip: BuildingTooltip
@export var i_scaling: InheritanceScaling

var is_hovering: bool = false
var is_selected: bool = false

var in_preview: bool = false
var tile_pos: Vector2i
var tiles_in_range_pos: Array[Vector2i]
var cable_manager: CableManager
var current_cable_count: int = 0

var building_data: BuildingData
var proc_scaling: InheritanceScaling


func _ready() -> void:
	building_data = data_res.duplicate()


func init() -> void:
	set_tiles_in_range()


func set_proc_scaling() -> void:
	proc_scaling = i_scaling.duplicate()


func get_building_info() -> Dictionary:
	return {}


func set_tiles_in_range() -> void:
	tile_pos = TileManager.get_tile_pos_from_local(position)
	tiles_in_range_pos.clear()
	tiles_in_range_pos = TileManager.get_neighbouring_tiles(building_data.tower_range, tile_pos)
	tiles_in_range_pos.append(tile_pos)


func set_in_preview(in_preview_arg: bool) -> void:
	in_preview = in_preview_arg


func _on_area_2d_mouse_entered() -> void:
	if in_preview:
		return
	
	sprite.material.set_shader_parameter("type", 1)
	is_hovering = true


func _on_area_2d_mouse_exited() -> void:
	if in_preview:
		return
	
	if !is_selected:
		sprite.material.set_shader_parameter("type", 0)
	
	is_hovering = false

#här
func _unhandled_input(event: InputEvent) -> void:
	if in_preview:
		return
	
	if event.is_action_pressed("Left_Mouse"):
		if in_preview:
			set_in_preview(false)
		
		if is_selected and !is_hovering:
			deselect_self()


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if in_preview:
		return
	
	if event.is_action_pressed("Left_Mouse"):
		if in_preview:
			set_in_preview(false)
			return
		
		if is_selected:
			deselect_self()
		else:
			select_self()
			
			if cable_manager:
				cable_manager.toggle_all_directions(true)


func deselect_self() -> void:
	is_selected = false
	cable_manager.toggle_all_directions(false)
	sprite.material.set_shader_parameter("type", 0)
	building_tooltip.visible = false
	building_tooltip.close_all()


func select_self() -> void:
	is_selected = true
	TileManager.set_tile_range_overlay(tiles_in_range_pos)
	sprite.material.set_shader_parameter("type", 1)
	building_tooltip.visible = true


func increment_cable_count() -> void:
	current_cable_count += 1


func get_cable_capacity() -> int:
	return building_data.cable_output_capacity


func at_cable_capacity_p() -> bool:
	return current_cable_count >= building_data.cable_output_capacity
