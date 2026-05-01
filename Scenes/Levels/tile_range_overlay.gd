extends CanvasGroup
class_name TileRangeOverlay

const OVERLAY = preload("res://Scenes/Levels/tile_overlay.tscn")


func _ready() -> void:
	TileManager.tile_range_overlay = self


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Left_Mouse"):
		clear_overlay()


func add_overlay(pos: Vector2) -> void:
	var overlay = OVERLAY.instantiate()
	add_child(overlay)
	overlay.position = pos + Vector2(0, -1)


func clear_overlay() -> void:
	for child in get_children():
		remove_child(child)
