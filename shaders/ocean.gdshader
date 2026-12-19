shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform vec4 deep_color : source_color = vec4(0.015, 0.10, 0.18, 1.0);
uniform vec4 crest_color : source_color = vec4(0.04, 0.34, 0.43, 1.0);
uniform float wave_height = 0.18;
uniform float wave_frequency = 0.055;
uniform float wave_speed = 0.8;

void vertex() {
    float wave_a = sin(VERTEX.x * wave_frequency + TIME * wave_speed);
    float wave_b = cos(VERTEX.z * wave_frequency * 1.35 + TIME * wave_speed * 0.72);
    VERTEX.y += (wave_a + wave_b) * wave_height;
}

void fragment() {
    float wave_mix = clamp(0.45 + sin(UV.x * 18.0 + TIME) * 0.12 + cos(UV.y * 14.0 - TIME * 0.7) * 0.10, 0.0, 1.0);
    ALBEDO = mix(deep_color.rgb, crest_color.rgb, wave_mix);
    ROUGHNESS = 0.28;
    METALLIC = 0.22;
}
