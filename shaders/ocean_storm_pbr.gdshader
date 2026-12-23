shader_type spatial;
render_mode blend_mix, cull_back, specular_schlick_ggx;

uniform vec4 deep_color : source_color = vec4(0.02, 0.14, 0.28, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.06, 0.42, 0.58, 1.0);
uniform float wave_height = 0.65;
uniform float wave_speed = 1.3;

varying float v_height;

void vertex() {
    float w1 = sin(VERTEX.x * 0.18 + TIME * wave_speed) * cos(VERTEX.z * 0.14 + TIME * wave_speed * 0.8);
    float h = w1 * wave_height;
    VERTEX.y += h;
    v_height = h;
}

void fragment() {
    float crest = smoothstep(-0.3, 0.9, v_height);
    ALBEDO = mix(deep_color.rgb, shallow_color.rgb, crest);
    ROUGHNESS = mix(0.08, 0.22, crest);
    METALLIC = 0.18;
    ALPHA = 0.92;
}
