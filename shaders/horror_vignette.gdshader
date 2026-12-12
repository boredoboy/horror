shader_type canvas_item;

uniform float danger : hint_range(0.0, 1.0) = 0.0;
uniform float panic : hint_range(0.0, 1.0) = 0.0;
uniform float grain_strength : hint_range(0.0, 0.2) = 0.045;

float rand(vec2 co) {
    return fract(sin(dot(co.xy, vec2(12.9898, 78.233)) + TIME * 17.0) * 43758.5453);
}

void fragment() {
    vec2 centered = UV - vec2(0.5);
    float dist = length(centered) * 1.414;

    float pulse = 0.5 + 0.5 * sin(TIME * (4.0 + danger * 8.0));
    float blood_edge = smoothstep(0.35, 1.05, dist) * danger * (0.65 + 0.35 * pulse);
    float dark_edge = smoothstep(0.25, 0.95, dist) * panic * 0.95;

    float grain = (rand(UV * 640.0) - 0.5) * grain_strength;
    vec3 col = mix(vec3(0.0), vec3(0.68, 0.03, 0.03), clamp(blood_edge * 1.3, 0.0, 1.0));
    float alpha = clamp(max(blood_edge * 0.78, dark_edge) + abs(grain) * 0.4, 0.0, 0.96);

    COLOR = vec4(col + vec3(grain), alpha);
}