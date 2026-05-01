extends Control
class_name CardBase

@export var card_background: TextureRect
@export var building_text: TextureRect
@export var card_frame: TextureRect
@export_enum("Missile", "Laser", "Thumper", "Excalibur", "Harvester", "Clock") var building_type: String
@export var data: Dictionary[String, BuildingData]
@export var data_con: VBoxContainer

@export var card_name: Label
@export var damage_spm: Label
@export var building_range: Label
@export var output_cap: Label
@export var description: Label

@onready var missile_sprite = preload("res://Assets/Buildings/Towers/Test_Missile_Tower.png")
@onready var laser_sprite = preload("res://Assets/Buildings/Towers/Laser_Tower_Single_Sprite.png")
@onready var thumper_sprite = preload("res://Assets/Buildings/Towers/Thumper_Single_Sprite.png")
@onready var excalibur_sprite = preload("res://Assets/Buildings/Towers/Excalibur_Single_Sprite.png")
@onready var harvester_sprite = preload("res://Assets/Buildings/Harvesters/Slime_Siphon_Single_Sprite.png")
@onready var clock_sprite = preload("res://Assets/Buildings/Towers/Clock_Tower_Single_Sprite.png")

var card_manager: CardManager
var building: BuildingBase

var card_is_consumed: bool = false


func init(manager: CardManager, building_arg: BuildingBase, type: CardManager.cards) -> void:
	set_card_sprite(type)
	card_manager = manager
	building = building_arg


func set_card_sprite(type: CardManager.cards) -> void:
	match type:
		CardManager.cards.MISSILE: 
			building_text.texture = missile_sprite
			set_labels("Missile")
		CardManager.cards.LASER: 
			building_text.texture = laser_sprite
			set_labels("Laser")
		CardManager.cards.THUMPER: 
			building_text.texture = thumper_sprite
			set_labels("Thumper")
		CardManager.cards.EXCALIBUR: 
			building_text.texture = excalibur_sprite
			set_labels("Excalibur")
		CardManager.cards.HARVESTER: 
			building_text.texture = harvester_sprite
			set_labels("Harvester")
		CardManager.cards.CLOCK: 
			building_text.texture = clock_sprite
			set_labels("Clock")


func set_labels(type: String) -> void:
	var label_data := data[type]
	card_name.text = label_data.building_type
	damage_spm.text = "Damage: " + str(label_data.damage) if label_data is TowerData else "Slime per minute: " + str(label_data.slime_per_minute)
	building_range.text = "Range: " + str(label_data.tower_range) + " tiles"
	output_cap.text = "Cable output capacity: " + str(label_data.cable_output_capacity)
	description.text = label_data.description


func get_building_info() -> Dictionary:
	return {
		"Name": data.building_type,
		"Range": data.tower_range,
		"CabCap": data.cable_output_capacity,
		"Description": data.description,
		"Damage": data.damage
	}


func dissolve() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_is_consumed = true
	card_frame.use_parent_material = true
	#card_manager.card_used(self)
	
	var tween = create_tween()
	tween.tween_method(_set_fade, 0.0, 1.0, 0.5)
	tween.tween_method(_set_dissolve, 1.0, 0.0, 0.6)
	tween.parallel().tween_property(data_con, "modulate:a", 0.0, 0.4)
	tween.parallel().tween_property(card_name, "modulate:a", 0.0, 0.4)
	
	tween.tween_callback(Callable(self, "dissolve_complete"))


func dissolve_complete() -> void:
	card_manager.remove_card(self)
	queue_free()


func _set_fade(value: float) -> void:
	var mat := card_background.material as ShaderMaterial
	mat.set_shader_parameter("fade", value)


func _set_dissolve(value: float) -> void:
	var mat := card_background.material as ShaderMaterial
	mat.set_shader_parameter("dissolve_value", value)


func _on_click_area_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("Left_Mouse") and !card_is_consumed:
		UIHandler.card_clicked(building)
		card_manager.card_clicked(self)
		deselect_all_buildings()


func deselect_all_buildings() -> void:
	var buildings = get_tree().get_nodes_in_group("Buildings")
	for e: BuildingBase in buildings:
		if e == building:
			continue
		
		e.deselect_self()


func _on_click_area_mouse_entered() -> void:
	card_frame.material.set_shader_parameter("type", 1)


func _on_click_area_mouse_exited() -> void:
	card_frame.material.set_shader_parameter("type", 0)
