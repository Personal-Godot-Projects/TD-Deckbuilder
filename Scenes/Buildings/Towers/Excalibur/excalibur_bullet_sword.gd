extends Sprite2D
class_name ExcaliburBulletSword

@export var gpu_particles_2d: GPUParticles2D


func toggle_particles(toggle: bool) -> void:
	gpu_particles_2d.restart()
	gpu_particles_2d.emitting = toggle
