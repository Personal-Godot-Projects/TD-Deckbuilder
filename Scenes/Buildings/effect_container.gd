extends PanelContainer
class_name EffectContainer

signal mouse_hover(is_hovering: bool)
signal clicked(e_con: EffectContainer, is_expanded_arg: bool)

@export var effect_name: RichTextLabel
@export var proc_chance: RichTextLabel
@export var description: RichTextLabel
@export var nine_patch_rect: NinePatchRect
@export var body_container: MarginContainer

const EXPANDED: int = 44
const MINIMIZED: int = 9

const ARROW_G: String = "[color=darkgray] > [/color]"
const GREY: String = "[color=darkgray]"
const WHITE: String = "[color=white]"
const CLR_END: String = "[/color]"

var is_expanded: bool = false


func set_effect_name(key: String, value: int) -> void:
	var stacks_and_name: String = str(value) + "  " + key + "  "
	effect_name.text = WHITE + stacks_and_name + CLR_END
	effect_name.text += set_string_active_color("1", value >= 1 and value < 3) + ARROW_G
	effect_name.text += set_string_active_color("3", value >= 3 and value < 5) + ARROW_G
	effect_name.text += set_string_active_color("5", value >= 5 and value < 7) + ARROW_G
	effect_name.text += set_string_active_color("7", value >= 7)


func set_effect_proc_chance(building: BuildingBase, key: String, stacks: int) -> void:
	var effect: InheritanceScaling.power
	match key:
		"Missile": effect = InheritanceScaling.power.MULTI_HIT
		"Laser": effect = InheritanceScaling.power.LASER_ORB
		"Thumper": effect = InheritanceScaling.power.KNOCK_UP
		"Excalibur": effect = InheritanceScaling.power.EXECUTION
		"Clock": effect = InheritanceScaling.power.CLOCK
	
	proc_chance.text = set_color_tag(stacks >= 1 and stacks < 3) + "(1) " + "Proc-Chance: " + str(floori(building.proc_scaling.get_proc_chance(1, effect))) + "%\n" + CLR_END
	proc_chance.text += set_color_tag(stacks >= 3 and stacks < 5) + "(3) " + "Proc-Chance: " + str(floori(building.proc_scaling.get_proc_chance(3, effect))) + "%\n" + CLR_END
	proc_chance.text += set_color_tag(stacks >= 5 and stacks < 7) + "(5) " + "Proc-Chance: " + str(floori(building.proc_scaling.get_proc_chance(5, effect))) + "%\n" + CLR_END
	proc_chance.text += set_color_tag(stacks >= 7) + "(7) " + "Proc-Chance: " + str(floori(building.proc_scaling.get_proc_chance(7, effect))) + "%\n" + CLR_END
	
	description.text = building.proc_scaling.get_effect_description(effect)


func set_string_active_color(value: String, is_white: bool) -> String:
	return set_white(value) if is_white else set_grey(value)


func set_color_tag(is_white: bool) -> String:
	return WHITE if is_white else GREY


func set_white(value: String) -> String:
	return WHITE + value + CLR_END


func set_grey(value: String) -> String:
	return GREY + value + CLR_END


func _on_mouse_entered() -> void:
	nine_patch_rect.modulate.v = 1.3
	emit_signal("mouse_hover", true)


func _on_mouse_exited() -> void:
	nine_patch_rect.modulate.v = 1.0
	emit_signal("mouse_hover", false)


func minimize() -> void:
	custom_minimum_size.y = MINIMIZED
	body_container.visible = false
	is_expanded = false


func expand() -> void:
	custom_minimum_size.y = EXPANDED
	body_container.visible = true
	is_expanded = true


func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("Left_Mouse"):
		emit_signal("clicked", self, is_expanded)
