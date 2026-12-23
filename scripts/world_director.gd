extends Node3D
class_name OmniWorldDirector

@export var sun_light: DirectionalLight3D
@export var rain_particles: GPUParticles3D
@export var athan_player: AudioStreamPlayer3D

var time_of_day: float = 17.5
var zone_radius: float = 420.0
var is_raining: bool = false
var offline_mode: bool = true

func _process(delta: float) -> void:
	time_of_day = fmod(time_of_day + delta * 0.08, 24.0)
	if sun_light:
		var sun_angle := ((time_of_day - 6.0) / 24.0) * TAU
		sun_light.rotation.x = -sin(sun_angle) * 1.2
		sun_light.light_energy = clampf(sin(sun_angle) * 1.45, 0.12, 1.45)
	zone_radius = maxf(45.0, zone_radius - delta * 2.1)

func trigger_rain(active: bool) -> void:
	is_raining = active
	if rain_particles:
		rain_particles.emitting = active

func play_makkah_athan() -> void:
	if athan_player and athan_player.stream:
		athan_player.play()
