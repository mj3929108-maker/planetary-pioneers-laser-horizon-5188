shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 sand_base_color : source_color = vec4(0.76, 0.56, 0.31, 1.0);
uniform float roughness_val : hint_range(0.0, 1.0) = 0.88;
uniform float tire_sink_strength : hint_range(0.0, 1.0) = 0.25;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec2 track_center = vec2(0.0, 0.0);

void vertex() {
    float dist = distance(VERTEX.xz, track_center);
    float groove = exp(-dist * dist * 0.35) * tire_sink_strength;
    VERTEX.y -= groove;
}

void fragment() {
    vec3 col = mix(sand_base_color.rgb, sand_base_color.rgb * 0.55, wetness);
    ALBEDO = col;
    ROUGHNESS = mix(roughness_val, 0.14, wetness);
    METALLIC = 0.02;
}
