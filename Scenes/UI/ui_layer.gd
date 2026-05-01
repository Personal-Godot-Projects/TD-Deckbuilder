extends CanvasLayer
class_name UILayer

signal init_complete

@export var spm_bar: ProgressBar
@export var spm_label: Label

@export var start_next_wave: Button
@export var repeat_wave: Button

var is_on_repeat: bool = false


func _ready() -> void:
	Initializer.ui_layer = self
	await Initializer.init_ui
	
	UIHandler.ui_layer = self
	
	await get_tree().process_frame
	emit_signal("init_complete")


func set_spm(spm: int) -> void:
	spm_bar.value = spm
	spm_label.text = "Slime per minute: " + str(spm)


func _on_start_next_wave_pressed() -> void:
	UIHandler.next_wave()
	next_wave_started()


func _on_repeat_wave_pressed() -> void:
	if is_on_repeat:
		is_on_repeat = false
	else:
		start_repeat_wave()


func start_repeat_wave() -> void:
	UIHandler.repeat_wave()
	is_on_repeat = true
	repeat_wave_started()


func next_wave_started() -> void:
	start_next_wave.disabled = true
	repeat_wave.disabled = true


func repeat_wave_started() -> void:
	start_next_wave.disabled = true


func wave_ended() -> void:
	if is_on_repeat:
		start_repeat_wave()
		return
	
	UIHandler.increment_wave()
	start_next_wave.disabled = false
	repeat_wave.disabled = false
