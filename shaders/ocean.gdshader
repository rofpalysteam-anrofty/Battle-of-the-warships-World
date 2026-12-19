shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform vec4 deep_color : source_color = vec4(0.006, 0.035, 0.075, 1.0);
uniform vec4 mid_color : source_color = vec4(0.012, 0.16, 0.24, 1.0);
uniform vec4 crest_color : source_color = vec4(0.48, 0.66, 0.70, 1.0);
uniform float wave_height = 0.34;
uniform float wave_frequency = 0.038;
uniform float wave_speed = 0.58;
uniform float normal_strength = 0.72;
uniform float foam_strength = 0.28;

float wave_field(vec2 p, float t) {
    float a = sin(p.x * wave_frequency * 0.72 + t) * 0.48;
    float b = cos(p.y * wave_frequency * 1.18 - t * 0.78) * 0.30;
    float c = sin((p.x + p.y * 0.72) * wave_frequency * 1.85 + t * 1.23) * 0.14;
    float d = cos((p.x * 0.45 - p.y) * wave_frequency * 2.8 - t * 1.65) * 0.08;
    float e = sin((p.x * 1.7 + p.y * 0.35) * wave_frequency * 3.9 + t * 1.9) * 0.045;
    float f = cos((p.y * 1.4 - p.x * 0.25) * wave_frequency * 4.6 - t * 2.2) * 0.035;
    return (a + b + c + d + e + f) * wave_height;
}

void vertex() {
    float t = TIME * wave_speed;
    VERTEX.y += wave_field(VERTEX.xz, t);
}

void fragment() {
    float t = TIME * wave_speed;
    vec2 p = UV * 500.0;
    float h = wave_field(p, t);
    float hx = wave_field(p + vec2(0.7, 0.0), t) - h;
    float hz = wave_field(p + vec2(0.0, 0.7), t) - h;
    vec3 wave_normal = normalize(vec3(-hx * normal_strength, 1.0, -hz * normal_strength));
    NORMAL = normalize(mix(NORMAL, wave_normal, 0.78));

    float broad = sin(UV.x * 13.0 + UV.y * 9.0 + t * 0.10) * 0.5 + 0.5;
    float cross_wave = cos(UV.x * 23.0 - UV.y * 16.0 - t * 0.16) * 0.5 + 0.5;
    float fine_a = sin(UV.x * 210.0 + UV.y * 38.0 + t * 1.7) * 0.5 + 0.5;
    float fine_b = cos(UV.y * 175.0 - UV.x * 31.0 - t * 1.35) * 0.5 + 0.5;
    float ripples = fine_a * 0.5 + fine_b * 0.5;
    float depth_mix = clamp(0.18 + broad * 0.20 + cross_wave * 0.12 + ripples * 0.08, 0.0, 0.72);
    vec3 water = mix(deep_color.rgb, mid_color.rgb, depth_mix);

    // Broken, narrow foam highlights follow intersecting wave crests.
    float crest_a = smoothstep(0.91, 0.995, fine_a);
    float crest_b = smoothstep(0.93, 0.998, fine_b);
    float foam = max(crest_a * 0.55, crest_b * 0.42) * foam_strength;
    float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.5);
    float sun_glint = smoothstep(0.94, 0.999, ripples) * 0.12;
    water = mix(water, crest_color.rgb, clamp(foam + fresnel * 0.12 + sun_glint, 0.0, 0.34));

    ALBEDO = water;
    ROUGHNESS = 0.27;
    METALLIC = 0.04;
    SPECULAR = 0.62;
}
