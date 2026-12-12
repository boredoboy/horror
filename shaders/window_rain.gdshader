shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

uniform vec4 glass_tint : source_color = vec4(0.32, 0.42, 0.52, 0.22);
uniform float rain_intensity : hint_range(0.0, 2.0) = 1.0;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void fragment() {
    vec2 uv = UV * vec2(8.0, 4.0);
    float t = TIME * 1.8;
    vec2 gv = fract(uv) - 0.5;
    vec2 id = floor(uv);
    float n = hash21(id);

    float y_off = fract(t * (0.4 + n * 0.5) + n);
    vec2 drop_pos = vec2((n - 0.5) * 0.65, 0.5 - y_off);
    float d = length((gv - drop_pos) * vec2(1.0, 2.2));
    float drop = smoothstep(0.14, 0.03, d) * rain_intensity;

    float streak = smoothstep(0.06, 0.0, abs(gv.x - drop_pos.x))
                 * smoothstep(drop_pos.y, drop_pos.y + 0.45, gv.y) * 0.35 * rain_intensity;

    ALBEDO = glass_tint.rgb + vec3(0.25) * (drop + streak);
    ROUGHNESS = clamp(0.18 - drop * 0.14, 0.03, 0.3);
    METALLIC = 0.05;
    ALPHA = clamp(glass_tint.a + (drop + streak) * 0.25, 0.14, 0.65);
}