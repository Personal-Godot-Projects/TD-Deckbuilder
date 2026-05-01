extends BuildingBase
class_name HarvesterBase

#@export var slime_per_minute: int = 10 
@export var damaged_1: GPUParticles2D
@export var damaged_2: GPUParticles2D
@export var damaged_3: GPUParticles2D
@export var main_sprite: Sprite2D
@export var max_essence: float = 10
@export var cbl_cover: Sprite2D

var data: HarvesterData
var spm: int

var max_health: int = 100
var current_health: float
var is_dead: bool = false

var accumulated_essence: int = 0


func init() -> void:
	super()
	main_sprite.frame = 0
	data = data_res.duplicate()
	spm = data.slime_per_minute
	add_to_group("Harvesters")
	set_health()


func set_health() -> void:
	current_health = max_health


func take_damage(damage: int) -> void:
	if is_dead:
		return
	
	current_health = clamp(current_health - damage, 0, max_health)
	if current_health == 0:
		damaged_3.emitting = true
		main_sprite.frame = main_sprite.hframes - 1
		cbl_cover.frame = cbl_cover.hframes - 1
		is_dead = true
	elif current_health / max_health < 0.33:
		damaged_2.emitting = true
	elif current_health / max_health < 0.66:
		damaged_1.emitting = true


func siphon_essence() -> void:
	accumulated_essence = min(accumulated_essence + 1, max_essence)
	set_fill_frame()


func set_fill_frame() -> void:
	var frame_percentage: float = max_essence / main_sprite.hframes
	var frame_i = min(floor(accumulated_essence / frame_percentage), main_sprite.hframes - 2)
	main_sprite.frame = frame_i
	cbl_cover.frame = frame_i
	
	if accumulated_essence == max_essence:
		spawn_primordial()
	
	#print("essence: ", accumulated_essence, ", frame:", main_sprite.frame)


func spawn_primordial() -> void:
	accumulated_essence = 0
	set_fill_frame()
	GelGlobal.spawn_primordial(self)


func get_building_info() -> Dictionary:
	return {
		"Name": data.building_type,
		"Range": data.tower_range,
		"CabCap": data.cable_output_capacity,
		"Description": data.description,
		"Spm": spm
	}


func add_to_harvester_handler() -> void:
	HarvesterHandler.add_harvester(self)


func reduce_effectiveness() -> void:
	max_essence = max_essence * 3


func _on_area_2d_mouse_entered() -> void:
	if in_preview:
		return
	
	main_sprite.material.set_shader_parameter("type", 1)
	is_hovering = true


func _on_area_2d_mouse_exited() -> void:
	if in_preview:
		return
	
	if !is_selected:
		main_sprite.material.set_shader_parameter("type", 0)
	
	is_hovering = false


func _unhandled_input(event: InputEvent) -> void:
	if in_preview:
		return
	
	if event.is_action_pressed("Left_Mouse"):
		if in_preview:
			set_in_preview(false)
		
		if is_selected and !is_hovering:
			deselect_self()


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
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
