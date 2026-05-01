extends Resource
class_name InheritanceScaling

@export_range(0.0, 100.0, 2.5) var multi_hit: Array[float] = [10.0, 25.0, 60.0, 100.0]
@export_range(0.0, 100.0, 2.5) var laser_orb: Array[float] = [10.0, 25.0, 60.0, 100.0]
@export_range(0.0, 100.0, 2.5) var knock_up: Array[float] = [10.0, 25.0, 60.0, 100.0]
@export_range(0.0, 100.0, 2.5) var execution: Array[float] = [10.0, 25.0, 60.0, 100.0]
@export_range(0.0, 100.0, 2.5) var clock: Array[float] = [10.0, 25.0, 60.0, 100.0]

@export var multi_hit_description: String = "Whenever the tower fires, there is a chance it may fire two additional times"
@export var laser_orb_description: String = "Summons an orb of dark energy above the target that fires at nearby enemies"
@export var knock_up_description: String = "Quakes the tile beneath the target, koncking up all enemies on that tile"
@export var execution_description: String = "Calls forth an executioners sword on the target, dealing damage based on missing health"
@export var clock_description: String = "Something with time, like copying damage dealt and dealing it again as DoT"

enum power {MULTI_HIT, LASER_ORB, KNOCK_UP, EXECUTION, CLOCK}


func get_proc_chance(stacks: int, power_arg: power) -> float:
	if stacks == 0:
		return 0
	
	var i = stacks
	if i >= 7:
		i = 3
	elif i >= 5:
		i = 2
	elif i >= 3:
		i = 1
	else:
		i = 0
	
	match power_arg:
		power.MULTI_HIT: return multi_hit[i]
		power.LASER_ORB: return laser_orb[i]
		power.KNOCK_UP: return knock_up[i]
		power.EXECUTION: return execution[i]
		power.CLOCK: return clock[i]
	
	return 0


func get_effect_description(power_arg: power) -> String:
	match power_arg:
		power.MULTI_HIT: return multi_hit_description
		power.LASER_ORB: return laser_orb_description
		power.KNOCK_UP: return knock_up_description
		power.EXECUTION: return execution_description
		power.CLOCK: return clock_description
	
	return ""
