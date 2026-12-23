extends CharacterBody3D
class_name PlayerIKHolsterController

@export var skeleton_ik_left_foot: SkeletonIK3D
@export var skeleton_ik_right_foot: SkeletonIK3D
@export var skeleton_ik_left_hand: SkeletonIK3D
@export var skeleton_ik_right_hand: SkeletonIK3D
@export var spine_holster_mount: BoneAttachment3D
@export var waist_pistol_mount: BoneAttachment3D
@export var primary_rifle: Node3D
@export var scope_camera: Camera3D

var active_slot: int = 1
var sway_time: float = 0.0
var scope_zoom_levels: Array[float] = [75.0, 42.0, 24.0, 12.0] # Normal, 2x, 4x, 8x
var current_zoom_index: int = 0
var stance: String = "stand" # stand | crouch | prone | swim | wudu_prayer

func _ready() -> void:
	if skeleton_ik_left_foot:
		skeleton_ik_left_foot.start()
	if skeleton_ik_right_foot:
		skeleton_ik_right_foot.start()
	equip_weapon(1)

func _physics_process(delta: float) -> void:
	sway_time += delta * velocity.length() * 0.42
	_update_back_holster_sway(delta)
	_update_foot_placement_ik()
	if scope_camera:
		scope_camera.fov = lerpf(scope_camera.fov, scope_zoom_levels[current_zoom_index], clampf(delta * 12.0, 0.0, 1.0))

func equip_weapon(slot: int) -> void:
	active_slot = slot
	if slot == 1 and primary_rifle and skeleton_ik_right_hand:
		primary_rifle.reparent(skeleton_ik_right_hand, false)
		primary_rifle.position = Vector3.ZERO
	elif slot == 2 and primary_rifle and spine_holster_mount:
		primary_rifle.reparent(spine_holster_mount, false)
		primary_rifle.rotation_degrees = Vector3(12.0, -90.0, 28.0)

func _update_back_holster_sway(delta: float) -> void:
	if active_slot != 1 and primary_rifle:
		var target_rot_z := 28.0 + sin(sway_time) * clampf(velocity.length() * 0.85, 0.0, 6.5)
		primary_rifle.rotation_degrees.z = lerpf(primary_rifle.rotation_degrees.z, target_rot_z, delta * 9.0)

func _update_foot_placement_ik() -> void:
	var space := get_world_3d().direct_space_state
	for foot_ik in [skeleton_ik_left_foot, skeleton_ik_right_foot]:
		if foot_ik == null:
			continue
		var origin := foot_ik.global_position + Vector3.UP * 0.65
		var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 1.4)
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			foot_ik.target = Transform3D(Basis.IDENTITY, hit["position"])

func cycle_scope_zoom() -> void:
	current_zoom_index = (current_zoom_index + 1) % scope_zoom_levels.size()
