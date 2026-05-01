extends Control
class_name BuildingTooltip

@export var effect_name: RichTextLabel
@export var description: RichTextLabel
@export var proc_chance: RichTextLabel
@export var v_box_container: VBoxContainer

const E_CON = preload("res://Scenes/Buildings/effect_container.tscn")

var parent: BuildingBase
var cable_manager: CableManager

var mouse_hovering: bool = false


func set_tooltip(building: BuildingBase, c_manager: CableManager) -> void:
	parent = building
	cable_manager = c_manager
	reset()
	set_all_effects()


func reset() -> void:
	for child in v_box_container.get_children():
		v_box_container.remove_child(child)


func set_all_effects() -> void:
	var effects: Dictionary = cable_manager.get_all_iherited_temp_stacks()
	for key in effects.keys():
		var value: int = effects[key]
		if value == 0:
			continue
		var new_e_con: EffectContainer = E_CON.instantiate()
		v_box_container.add_child(new_e_con)
		new_e_con.set_effect_name(key, value)
		new_e_con.set_effect_proc_chance(parent, key, value)
		new_e_con.connect("mouse_hover", Callable(self, "mouse_hovering_tooltip"))
		new_e_con.connect("clicked", Callable(self, "effect_clicked"))


func effect_clicked(effect_con: EffectContainer, is_expanded) -> void:
	close_all()
	if !is_expanded:
		effect_con.expand()


func close_all() -> void:
	for child: EffectContainer in v_box_container.get_children():
		child.minimize()



func mouse_hovering_tooltip(is_hovering: bool) -> void:
	mouse_hovering = is_hovering


func mouse_is_hovering_p() -> bool:
	return mouse_hovering
