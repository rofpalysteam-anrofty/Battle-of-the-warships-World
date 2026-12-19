shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform vec4 deep_color : source_color = vec4(0.008, 0.055, 0.105, 1.0);
uniform vec4 mid_color : source_color = vec4(0.018, 0.19, 0.28, 1.0);
uniform vec4 crest_color : source_color = vec4(0.30, 0.48, 0.52, 1.0);
uniform float wave_height = 0.22;
uniform float wave_frequency = 0.052;
uniform float wave_speed = 0.72;

void vertex() {
    float t = TIME * wave_speed;
    float broad = sin(VERTEX.x * wave_frequency + t) * 0.58;
    float cross_wave = cos(VERTEX.z * wave_frequency * 1.27 - t * 0.82) * 0.34;
    float fine_wave = sin((VERTEX.x + VERTEX.z) * wave_frequency * 2.1 + t * 1.35) * 0.12;
    VERTEX.y += (broad + cross_wave + fine_wave) * wave_height;
}

void fragment() {
    float long_ripple = sin(UV.x * 42.0 + TIME * 0.55) * 0.5 + 0.5;
    float cross_ripple = cos(UV.y * 34.0 - TIME * 0.42) * 0.5 + 0.5;
    float ripple = long_ripple * 0.55 + cross_ripple * 0.45;
    float broad_variation = sin(UV.x * 8.0 + UV.y * 5.0 + TIME * 0.12) * 0.5 + 0.5;
    float water_depth = clamp(0.18 + ripple * 0.22 + broad_variation * 0.12, 0.0, 1.0);
    ALBEDO = mix(deep_color.rgb, mid_color.rgb, water_depth);
    float glint = smoothstep(0.86, 0.99, ripple) * 0.18;
    ALBEDO = mix(ALBEDO, crest_color.rgb, glint);
    ROUGHNESS = 0.19;
    METALLIC = 0.30;
    SPECULAR = 0.72;
}
