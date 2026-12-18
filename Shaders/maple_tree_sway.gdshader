shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.9;
uniform float alpha_cutoff : hint_range(0.0, 1.0) = 0.5;

uniform vec2 wind_dir = vec2(1.0, 0.3);
uniform float wind_strength : hint_range(0.0, 2.0) = 0.5;
uniform float wind_speed = 1.0;

// main bend
uniform float tree_height = 10.0;
uniform float bend_amount = 0.5;

// leaf detail
uniform float edge_amp = 0.08;
uniform float leaf_amp = 0.1;

float smooth_curve(float x) { return x * x * (3.0 - 2.0 * x); }
float tri_wave(float x) { return abs(fract(x + 0.5) * 2.0 - 1.0); }
float smooth_tri(float x) { return smooth_curve(tri_wave(x)); }

void vertex() {
    float t = TIME * wind_speed;

    // Gusts: slow, irregular strength so it never feels rhythmic
    float gust = 0.6 + 0.25 * sin(t * 0.35) + 0.15 * sin(t * 0.91 + 1.7);
    float w = wind_strength * gust;

    // Leaf detail (R = edge stiffness, G = phase, B = leaf stiffness)
    float ph = COLOR.g * 6.2831;
    float edge = (smooth_tri(t * 1.975 + ph) + smooth_tri(t * 0.793 + ph)) - 1.0;
    float leaf = (smooth_tri(t * 0.375 + ph) + smooth_tri(t * 0.193 + ph)) - 1.0;

    VERTEX.xz += NORMAL.xz * edge * COLOR.r * edge_amp * w;
    VERTEX.y  += leaf * COLOR.b * leaf_amp * w;

    // Main bend by height, keeping distance from the root so branches don't stretch
    float h = clamp(VERTEX.y / tree_height, 0.0, 1.0);
    float len = length(VERTEX);
    vec3 p = VERTEX + vec3(wind_dir.x, 0.0, wind_dir.y) * w * h * h * bend_amount * tree_height * 0.1;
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