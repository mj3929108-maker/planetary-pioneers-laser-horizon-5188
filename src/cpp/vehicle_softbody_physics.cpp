#include "vehicle_softbody_physics.hpp"
#include <godot_cpp/core/class_db.hpp>
#include <algorithm>
#include <cmath>

using namespace godot;

void OmniVehicleSoftBody::_bind_methods() {
    ClassDB::bind_method(D_METHOD("set_tire_psi", "psi"), &OmniVehicleSoftBody::set_tire_psi);
    ClassDB::bind_method(D_METHOD("get_tire_psi"), &OmniVehicleSoftBody::get_tire_psi);
    ClassDB::bind_method(D_METHOD("set_drive_mode_index", "mode_idx"), &OmniVehicleSoftBody::set_drive_mode_index);
    ClassDB::bind_method(D_METHOD("set_gear_index", "gear_idx"), &OmniVehicleSoftBody::set_gear_index);
    ClassDB::bind_method(D_METHOD("set_door_open_target", "deg"), &OmniVehicleSoftBody::set_door_open_target);
    ClassDB::bind_method(D_METHOD("toggle_winch", "active"), &OmniVehicleSoftBody::toggle_winch);
    ClassDB::bind_method(D_METHOD("apply_ccd_impact", "impact_point", "impulse_force"), &OmniVehicleSoftBody::apply_ccd_impact);
    ClassDB::bind_method(D_METHOD("get_sand_sink_depth"), &OmniVehicleSoftBody::get_sand_sink_depth);
    ClassDB::bind_method(D_METHOD("get_gear_label"), &OmniVehicleSoftBody::get_gear_label);
}

OmniVehicleSoftBody::OmniVehicleSoftBody() {
    set_continuous_cd(true);
}

OmniVehicleSoftBody::~OmniVehicleSoftBody() {}

void OmniVehicleSoftBody::_physics_process(double delta) {
    if (!ignition_on) return;

    const float pressure_norm = std::clamp((tire_psi - 8.0f) / 32.0f, 0.0f, 1.0f);
    float sink = 0.19f * (0.38f + pressure_norm * 0.85f);
    if (drive_mode == DriveMode::MODE_4L) sink *= 0.78f;
    if (drive_mode == DriveMode::DIFF_LOCK) sink *= 0.74f;
    sand_sink_depth = sink;

    if (winch_engaged) {
        apply_central_force(-get_global_transform().basis.get_column(2) * 18500.0f);
    }

    float torque_mult = 1.0f;
    switch (drive_mode) {
        case DriveMode::MODE_2H: torque_mult = 0.75f; break;
        case DriveMode::MODE_4H: torque_mult = 1.05f; break;
        case DriveMode::MODE_4L: torque_mult = 1.65f; break;
        case DriveMode::DIFF_LOCK: torque_mult = 1.85f; break;
    }

    if (current_gear == AutoGear::P || current_gear == AutoGear::N) {
        set_engine_force(0.0f);
    } else if (current_gear == AutoGear::R) {
        set_engine_force(-std::abs(get_engine_force()) * torque_mult * 0.6f);
    } else {
        set_engine_force(get_engine_force() * torque_mult);
    }
}

void OmniVehicleSoftBody::set_tire_psi(float psi) { tire_psi = std::clamp(psi, 8.0f, 40.0f); }
float OmniVehicleSoftBody::get_tire_psi() const { return tire_psi; }
void OmniVehicleSoftBody::set_drive_mode_index(int mode_idx) { drive_mode = static_cast<DriveMode>(std::clamp(mode_idx, 0, 3)); }
void OmniVehicleSoftBody::set_gear_index(int gear_idx) { current_gear = static_cast<AutoGear>(std::clamp(gear_idx, 0, 7)); }
void OmniVehicleSoftBody::set_door_open_target(float deg) { door_open_angle_deg = std::clamp(deg, 0.0f, 65.0f); }
void OmniVehicleSoftBody::toggle_winch(bool active) { winch_engaged = active; }

void OmniVehicleSoftBody::apply_ccd_impact(const Vector3 &impact_point, float impulse_force) {
    metal_deformation = std::clamp(metal_deformation + (impulse_force / 25000.0f), 0.0f, 1.0f);
    apply_impulse(impact_point.normalized() * (-impulse_force * 0.35f), impact_point);
}

float OmniVehicleSoftBody::get_sand_sink_depth() const { return sand_sink_depth; }

String OmniVehicleSoftBody::get_gear_label() const {
    switch (current_gear) {
        case AutoGear::P: return "P";
        case AutoGear::R: return "R";
        case AutoGear::N: return "N";
        case AutoGear::D: return "D";
        case AutoGear::G4: return "4";
        case AutoGear::G3: return "3";
        case AutoGear::G2: return "2";
        case AutoGear::L: return "L";
    }
    return "D";
}
