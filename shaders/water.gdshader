shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 deep_color : source_color = vec4(0.008, 0.075, 0.12, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.035, 0.28, 0.34, 1.0);
uniform float wave_speed = 0.7;
uniform float wave_height = 0.42;

varying vec3 world_pos;

float wave(vec2 p, vec2 d, float frequency, float amplitude, float t) {
    return sin(dot(p, d) * frequency + t) * amplitude;
}

void vertex() {
    vec3 p = VERTEX;
    float t = TIME * wave_speed;
    float h = wave(p.xz, normalize(vec2(1.0, 0.35)), 0.12, wave_height, t);
    h += wave(p.xz, normalize(vec2(-0.45, 1.0)), 0.19, wave_height * 0.42, -t * 1.3);
    h += wave(p.xz, normalize(vec2(0.8, -0.7)), 0.31, wave_height * 0.18, t * 1.8);
    VERTEX.y += h;
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    float crest = clamp(0.5 + sin(world_pos.x * 0.13 + world_pos.z * 0.08 + TIME) * 0.18, 0.0, 1.0);
    ALBEDO = mix(deep_color.rgb, shallow_color.rgb, crest);
    METALLIC = 0.18;
    ROUGHNESS = 0.24;
    SPECULAR = 0.82;
}
