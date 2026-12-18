shader_type spatial;
render_mode cull_disabled;

// --- Textures ---
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D wind_noise : repeat_enable, filter_linear_mipmap;

// --- Look ---
uniform vec3 tint : source_color = vec3(1.0);
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.25;
uniform float backlight_amount : hint_range(0.0, 1.0) = 0.35;
uniform float ao_strength : hint_range(0.0, 1.0) = 0.6;

// --- Wind sway ---
uniform vec2 wind_direction = vec2(1.0, 0.3);
uniform float wind_speed = 1.5;
uniform float wind_strength = 0.15;
uniform float wind_scale = 0.4;
uniform float bend_power = 1.5;

// --- Noise lighting ---
uniform float noise_scale = 0.08;    // lower = bigger waves
uniform float noise_speed = 0.06;    // how fast the waves travel
uniform float light_variation : hint_range(0.0, 1.0) = 0.3;
uniform float normal_tilt : hint_range(0.0, 1.0) = 0.25;

varying float v_ao;
varying vec3 v_world_pos;

void vertex() {
    // Painted vertex color: R = sway weight and occlusion (black = root, red = tip)
    float weight = pow(clamp(COLOR.r, 0.0, 1.0), bend_power);
    v_ao = COLOR.r;

    // Wind sway, phase offset by world position so clumps don't move in sync
    vec3 wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vec2 dir = normalize(wind_direction);
    float phase = dot(wpos.xz, dir) * wind_scale;

    float sway = sin(TIME * wind_speed + phase)
               + 0.5 * sin(TIME * wind_speed * 2.3 + phase * 1.7);

    vec3 wind_world = vec3(dir.x, 0.0, dir.y) * sway * wind_strength * weight;
    VERTEX += inverse(mat3(MODEL_MATRIX)) * wind_world;

    // World position for the noise lighting in fragment()
    v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec4 tex = texture(albedo_tex, UV);
    ALBEDO = tex.rgb * tint;
    ALPHA = tex.a;
    ALPHA_SCISSOR_THRESHOLD = alpha_scissor;

    ROUGHNESS = 1.0;
    SPECULAR = 0.0;

    // Scrolling noise travels along the wind direction
    vec2 wdir = normalize(wind_direction);
    vec2 noise_uv = v_world_pos.xz * noise_scale - wdir * TIME * noise_speed;
    float n = texture(wind_noise, noise_uv).r;

    // Brighter and darker patches
    float wave = mix(1.0 - light_variation, 1.0 + light_variation * 0.5, n);
    ALBEDO *= wave;

    // Normal: world-up, tilted slightly along the wind by the noise
    vec2 tilt = wdir * (n - 0.5) * normal_tilt;
    vec3 world_normal = normalize(vec3(tilt.x, 1.0, tilt.y));
    NORMAL = normalize((VIEW_MATRIX * vec4(world_normal, 0.0)).xyz);

    // Root darkening
    AO = mix(1.0 - ao_strength, 1.0, clamp(v_ao, 0.0, 1.0));
    AO_LIGHT_AFFECT = 1.0;

    BACKLIGHT = ALBEDO * backlight_amount;
}