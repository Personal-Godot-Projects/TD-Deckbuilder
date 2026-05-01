extends Node

var ui_layer: UILayer
var preview_layer: PreviewLayer
var card_manager: CardManager

var current_map: MapBase


func set_spm(spm: int) -> void:
	ui_layer.set_spm(spm)


func card_clicked(building: BuildingBase) -> void:
	preview_layer.action_pressed(building)


func card_aborted() -> void:
	card_manager.card_aborted()


func building_placed() -> void:
	card_manager.building_placed()


func next_wave() -> void:
	current_map.next_wave()
	card_manager.remove_all_active_cards()


func repeat_wave() -> void:
	current_map.repeat_wave()


func wave_started() -> void:
	ui_layer.wave_started()


func wave_ended() -> void:
	ui_layer.wave_ended()


func increment_wave() -> void:
	current_map.increment_wave()
	card_manager.load_new_cards()
