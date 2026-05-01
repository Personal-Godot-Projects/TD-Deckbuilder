extends Line2D
class_name CableBase

@export var cable_shadow: Line2D
@export var cable_direction: Line2D


func init(building_a: BuildingBase, building_b: BuildingBase, distance: int) -> void:
	var curve_magnitude = (5.3 * distance) + (1 + 1 * distance)
	points = make_curve(Vector2(building_a.cable_pos.global_position.x, building_a.cable_pos.global_position.y), Vector2(building_b.cable_pos.global_position.x, building_b.cable_pos.global_position.y), curve_magnitude)
	cable_shadow.points = make_curve(building_a.global_position, building_b.global_position, 4 * distance)
	cable_direction.points = [building_a.global_position, building_b.global_position]


func make_curve(from: Vector2, to: Vector2, sag: float = 20.0, segments: int = 20) -> Array[Vector2]:
	var new_points: Array[Vector2] = []
	
	var mid = (from + to) / 2
	mid.y += sag
	
	for i in range(segments + 1):
		var t = float(i) / segments
		
		# Quadratic Bezier interpolation
		var a = from.lerp(mid, t)
		var b = mid.lerp(to, t)
		var point = a.lerp(b, t)
		
		new_points.append(point)
	
	return new_points


func toggle_direction(value: bool) -> void:
	cable_direction.visible = value
