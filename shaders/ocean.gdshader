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
    return (a + b + c + d) * wave_height;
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

    float broad = sin(UV.x * 17.0 + UV.y * 11.0 + t * 0.12) * 0.5 + 0.5;
    float fine_a = sin(UV.x * 190.0 + t * 1.6) * 0.5 + 0.5;
    float fine_b = cos(UV.y * 145.0 - t * 1.25) * 0.5 + 0.5;
    float ripples = fine_a * 0.52 + fine_b * 0.48;
    float depth_mix = clamp(0.22 + broad * 0.26 + ripples * 0.12, 0.0, 1.0);
    vec3 water = mix(deep_color.rgb, mid_color.rgb, depth_mix);

    float crest = smoothstep(0.78, 0.98, ripples) * foam_strength;
    float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0);
    float sun_glint = smoothstep(0.90, 0.995, ripples) * 0.18;
    water = mix(water, crest_color.rgb, clamp(crest + fresnel * 0.16 + sun_glint, 0.0, 0.48));

    ALBEDO = water;
    ROUGHNESS = 0.16;
    METALLIC = 0.16;
    SPECULAR = 0.82;
}
