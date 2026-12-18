shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.9;
uniform float alpha_cutoff : hint_range(0.0, 1.0) = 0.5;

uniform vec2 wind_dir = vec2(1.0, 0.3);
uniform float wind_strength : hint_range(0.0, 2.0) = 0.7;
uniform float wind_speed = 0.7;

// Tree size in Godot units (origin must be at the base of the trunk)
uniform float tree_height = 10.0;
uniform float tree_radius = 5.0;

// Main bend
uniform float bend_amount = 0.35;

// Leaf and strand detail
uniform float edge_amp = 0.05;
uniform float swing_amp = 0.35;
uniform float bob_amp = 0.12;

float smooth_curve(float x) { return x * x * (3.0 - 2.0 * x); }
float tri_wave(float x) { return abs(fract(x + 0.5) * 2.0 - 1.0); }
float smooth_tri(float x) { return smooth_curve(tri_wave(x)); }

void vertex() {
    float t = TIME * wind_speed;

    // Gusts: slow, irregular strength so it never feels rhythmic
    float gust = 0.6 + 0.25 * sin(t * 0.35) + 0.15 * sin(t * 0.91 + 1.7);
    float w = wind_strength * gust;

    vec3 wdir = normalize(vec3(wind_dir.x, 0.0, wind_dir.y));

    // Vertex colors (R = edge stiffness, G = per-leaf phase, B = leaf stiffness)
    //float ph = COLOR.g * 6.2831;
	float ph = COLOR.g * 6.2831 + VERTEX.x * 0.35 + VERTEX.z * 0.25;
    float edge  = (smooth_tri(t * 1.975 + ph) + smooth_tri(t * 0.793 + ph)) - 1.0;
    float swing = (smooth_tri(t * 0.375 + ph) + smooth_tri(t * 0.193 + ph)) - 1.0;
    float bob   = smooth_tri(t * 0.6 + ph * 1.3) - 0.5;

    // Thin leaf edge flutter
    VERTEX.xz += NORMAL.xz * edge * COLOR.r * edge_amp * w;

    // Strands swing like pendulums along the wind, plus a small vertical bob
    VERTEX += wdir * (swing + 0.4) * COLOR.b * swing_amp * w;
    VERTEX.y += bob * COLOR.b * bob_amp * w;

    // Main bend: depends on height AND distance from the trunk,
    // so low hanging strands still move
    float h = clamp(VERTEX.y / tree_height, 0.0, 1.0);
    float r = clamp(length(VERTEX.xz) / tree_radius, 0.0, 1.0);
    float bend = max(h, r * 0.8);

    float len = length(VERTEX);
    vec3 p = VERTEX + wdir * w * bend * bend * bend_amount * tree_height * 0.1;
    if (len > 0.001) {
        VERTEX = normalize(p) * len;
    }
}

void fragment() {
    vec4 tex = texture(albedo_tex, UV);
    ALBEDO = tex.rgb;
    ALPHA = tex.a;
    ALPHA_SCISSOR_THRESHOLD = alpha_cutoff;
    ROUGHNESS = roughness;
    NORMAL_MAP = texture(normal_tex, UV).rgb;
    NORMAL_MAP_DEPTH = normal_strength;
}