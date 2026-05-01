extends DeathLaserBeam
class_name MiniLaserBeam

var orb: MiniLaserOrb


func set_orb(orb_arg: MiniLaserOrb) -> void:
	orb = orb_arg


func update_line(new_b: Vector2, _from: Vector2, new_rotation):
	if !orb:
		return
	
	current_b = new_b
	inner_line.points = [to_local(orb.spawn.global_position), current_b]
	outer_line.points = [to_local(orb.spawn.global_position), current_b]
	sparks.position = current_b
	sparks.global_rotation = new_rotation
