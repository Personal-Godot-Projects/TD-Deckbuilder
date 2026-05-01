extends Resource
class_name BuildingData

@export_enum("Missile Swarm", "Malevolent Gaze", "Thumper", "Excalibur", "Harvester", "Chrono Engine") var building_type: String
@export var description: String = ""
@export_range(1, 5, 1) var cable_output_capacity: int = 2
@export_range(0, 10, 1) var tower_range: int = 1
