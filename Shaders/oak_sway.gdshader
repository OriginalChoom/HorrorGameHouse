shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.9;
uniform float alpha_cutoff : hint_range(0.0, 1.0) = 0.5;

// Tick this on the bark/trunk material so it only gets the main sway
uniform bool is_bark = false;

uniform vec2 wind_dir = vec2(1.0, 0.3);
uniform float wind_strength : hint_range(0.0, 2.0) = 0.5;
uniform float wind_speed = 0.5;

// Tree size in Godot units (origin must be at the base of the trunk)
uniform float tree_height = 12.0;

// Main sway
uniform float sway_amount = 0.6;     // how far the top moves, in Godot units
uniform float sway_lag : hint_range(0.0, 1.0) = 0.15; // 0 = perfectly rigid, higher = canopy trails the trunk

// Leaf detail
uniform float flutter_amp = 0.08;
uniform float edge_amp = 0.03;       // set to 0 for leaves that never deform

float smooth_curve(float x) { return x * x * (3.0 - 2.0 * x); }
float tri_wave(float x) { return abs(fract(x + 0.5) * 2.0 - 1.0); }
float smooth_tri(float x) { return smooth_curve(tri_wave(x)); }

void vertex() {
    // Each tree gets its own timing based on where it stands in the world
    float tree_phase = dot(MODEL_MATRIX[3].xz, vec2(0.37, 0.53));
    float t = TIME * wind_speed + tree_phase;

    vec3 wdir = normalize(vec3(wind_dir.x, 0.0, wind_dir.y));

    // Main sway: one smooth motion for the whole tree, scaled by height
    float h = clamp(VERTEX.y / tree_height, 0.0, 1.0);
    float tl = t - h * sway_lag * 3.0;

    // Slow irregular gusts plus a gentle back and forth
    float gust = 0.55 + 0.25 * sin(tl * 0.35) + 0.15 * sin(tl * 0.91 + 1.7);
    float sway = sin(tl * 0.9) * 0.5 + 0.5; // 0..1
    float w = wind_strength * gust;

    vec3 base = VERTEX;
    vec3 moved = base + wdir * (sway * w * sway_amount * h * h);

    // Keep distance from the root so branches never stretch
    float len = length(base);
    if (len > 0.001) {
        moved = normalize(moved) * len;
    }

    // Leaf detail: R = edge stiffness, G = per-leaf phase, B = leaf stiffness
    vec3 detail = vec3(0.0);
    if (!is_bark) {
        float ph = COLOR.g * 6.2831;   // same for every vertex of a leaf
        float dt = t * 3.5;
        float edge = smooth_tri(dt * 1.975 + ph) - 0.5;
        float flut = (smooth_tri(dt * 0.375 + ph) + smooth_tri(dt * 0.193 + ph)) - 1.0;

        // Whole-leaf motion along the wind, so the card moves rigidly
        detail += wdir * flut * COLOR.b * flutter_amp * w;
        // Small edge flutter, off if edge_amp is 0
        detail += vec3(NORMAL.x, 0.0, NORMAL.z) * edge * COLOR.r * edge_amp * w;
    }

    VERTEX = moved + detail;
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