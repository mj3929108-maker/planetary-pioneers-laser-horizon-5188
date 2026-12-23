extends CanvasLayer
class_name AdaptiveHudController

## Automatically adapts touch controls for Combat, Driving, and Flight in Landscape & Portrait

@onready var combat_group: Control = $CombatTouchGroup
@onready var vehicle_group: Control = $VehicleTouchGroup
@onready var flight_group: Control = $FlightTouchGroup
@onready var telemetry_label: Label = $GpsRadarPanel/TelemetryLabel
@onready var gear_btn: Button = $VehicleTouchGroup/GearCycleBtn

enum ControlMode { COMBAT, VEHICLE, FLIGHT }
var active_mode: ControlMode = ControlMode.COMBAT
var gear_index: int = 3
var mode_index: int = 1
var deflated: bool = false
var winch_on: bool = false

func set_control_mode(mode: ControlMode) -> void:
	active_mode = mode
	if combat_group: combat_group.visible = (mode == ControlMode.COMBAT)
	if vehicle_group: vehicle_group.visible = (mode == ControlMode.VEHICLE)
	if flight_group: flight_group.visible = (mode == ControlMode.FLIGHT)

func _on_scope_pressed() -> void:
	var player := get_tree().current_scene.get_node_or_null("PlayerOperator")
	if player and player.has_method("cycle_scope_zoom"):
		player.cycle_scope_zoom()

func _on_holster_pressed() -> void:
	var player := get_tree().current_scene.get_node_or_null("PlayerOperator")
	if player and player.has_method("equip_weapon"):
		var next_slot := 2 if player.get("active_slot") == 1 else 1
		player.equip_weapon(next_slot)

func _on_enter_vehicle_pressed() -> void:
	set_control_mode(ControlMode.VEHICLE)
	if telemetry_label:
		telemetry_label.text = "4x4 MODE · GEAR D · 32 PSI"

func _on_exit_vehicle_pressed() -> void:
	set_control_mode(ControlMode.COMBAT)
	if telemetry_label:
		telemetry_label.text = "COMBAT · SKELETON IK ACTIVE"

func _on_athan_pressed() -> void:
	var world := get_tree().current_scene
	if world and world.has_method("play_makkah_athan"):
		world.play_makkah_athan()

func _on_gear_cycle_pressed() -> void:
	gear_index = (gear_index + 1) % 8
	var veh := get_tree().current_scene.get_node_or_null("Vehicle4x4")
	if veh and veh.has_method("set_gear_index"):
		veh.set_gear_index(gear_index)
		if gear_btn and veh.has_method("get_gear_label"):
			gear_btn.text = "GEAR " + veh.get_gear_label()

func _on_transfer_cycle_pressed() -> void:
	mode_index = (mode_index + 1) % 4
	var veh := get_tree().current_scene.get_node_or_null("Vehicle4x4")
	if veh and veh.has_method("set_drive_mode_index"):
		veh.set_drive_mode_index(mode_index)

func _on_deflate_pressed() -> void:
	deflated = not deflated
	var veh := get_tree().current_scene.get_node_or_null("Vehicle4x4")
	if veh and veh.has_method("set_tire_psi"):
		veh.set_tire_psi(14.0 if deflated else 32.0)

func _on_winch_pressed() -> void:
	winch_on = not winch_on
	var veh := get_tree().current_scene.get_node_or_null("Vehicle4x4")
	if veh and veh.has_method("toggle_winch"):
		veh.toggle_winch(winch_on)

func _on_doors_pressed() -> void:
	var veh := get_tree().current_scene.get_node_or_null("Vehicle4x4")
	if veh and veh.has_method("toggle_doors"):
		veh.toggle_doors()
