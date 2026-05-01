extends Sprite2D
class_name SlimeBall

const MIN_HEIGHT: float = 8


func attack(_target: BuildingBase) -> void:
	pass


#func attack(target: BuildingBase) -> void:
	#var target_pos = target.global_position
	#var peak_height = set_height(target_pos)
	#
	#tween_first_half(peak_height, target_pos)
#
#
#func set_height(target_pos: Vector2) -> float:
	#if target_pos.y > global_position.y:
		#return global_position.y - MIN_HEIGHT
	#else:
		#return target_pos.y - MIN_HEIGHT
#
#
#func tween_first_half(peak_height: float, target_pos: Vector2) -> void:
	#var tween = create_tween()
	#tween.tween_property(self, "global_position:y", peak_height, 0.15).set_ease(Tween.EASE_OUT)
	#tween.parallel().tween_property(self, "global_position:x", target_pos.x, 0.5)
	#tween.parallel().tween_property(self, "global_position:y", target_pos.y, 0.15).set_ease(Tween.EASE_IN).set_delay(0.3)
