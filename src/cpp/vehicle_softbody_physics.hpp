#ifndef OMNI_VEHICLE_SOFTBODY_PHYSICS_HPP
#define OMNI_VEHICLE_SOFTBODY_PHYSICS_HPP

#include <godot_cpp/classes/vehicle_body3d.hpp>
#include <godot_cpp/variant/vector3.hpp>
#include <godot_cpp/variant/string.hpp>

namespace godot {

enum class AutoGear { P, R, N, D, G4, G3, G2, L };
enum class DriveMode { MODE_2H, MODE_4H, MODE_4L, DIFF_LOCK };

class OmniVehicleSoftBody : public VehicleBody3D {
    GDCLASS(OmniVehicleSoftBody, VehicleBody3D)

private:
    float tire_psi = 32.0f;
    float sand_sink_depth = 0.0f;
    float door_open_angle_deg = 0.0f;
    float window_open_ratio = 0.0f;
    bool ignition_on = true;
    bool winch_engaged = false;
    AutoGear current_gear = AutoGear::D;
    DriveMode drive_mode = DriveMode::MODE_4H;
    float metal_deformation = 0.0f;

protected:
    static void _bind_methods();

public:
    OmniVehicleSoftBody();
    ~OmniVehicleSoftBody();

    void _physics_process(double delta) override;
    void set_tire_psi(float psi);
    float get_tire_psi() const;
    void set_drive_mode_index(int mode_idx);
    void set_gear_index(int gear_idx);
    void set_door_open_target(float deg);
    void toggle_winch(bool active);
    void apply_ccd_impact(const Vector3 &impact_point, float impulse_force);
    float get_sand_sink_depth() const;
    String get_gear_label() const;
};

} // namespace godot

#endif
