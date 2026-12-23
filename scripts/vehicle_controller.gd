extends OmniVehicleSoftBody
class_name VehicleController4x4

@onready var left_door: Node3D = $LeftDoorHinge
@onready var right_door: Node3D = $RightDoorHinge
var doors_open: bool = false

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	var target_rad := deg_to_rad(65.0) if doors_open else 0.0
	if left_door:
		left_door.rotation.y = lerpf(left_door.rotation.y, -target_rad, clampf(delta * 8.0, 0.0, 1.0))
	if right_door:
		right_door.rotation.y = lerpf(right_door.rotation.y, target_rad, clampf(delta * 8.0, 0.0, 1.0))

func toggle_doors() -> void:
	doors_open = not doors_open
	set_door_open_target(65.0 if doors_open else 0.0)
