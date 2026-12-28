// The sky, and the wet floor with the reflection
precision highp float;
varying vec3 v_world;
varying vec4 v_clip;
uniform vec3 u_eye;
uniform vec4 u_grid;    // the distance between two helmets, how many beside each other; w 1: the floor
uniform sampler2D u_mirror;
uniform vec4 u_look;    // time; which way up the target is; how far the colours of the levels reach; 1: the mirrored world
const vec3 SUN = vec3(-0.35, 0.92, 0.17);
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p)
{
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec3 sky(vec3 d, float soft)
{
    float h = d.z, m = max(dot(d, normalize(SUN)), 0.0);
    vec3 c = mix(vec3(1.0, 0.50, 0.24), vec3(0.42, 0.25, 0.44), smoothstep(0.0, 0.24, h));
    c = mix(c, vec3(0.055, 0.085, 0.24), smoothstep(0.12, 0.75, h));
    c += vec3(1.0, 0.45, 0.14) * pow(m, 7.0) * 0.55;
    // the other half of the sky, behind the camera, still has light: without it the metal would be black
    c += (vec3(0.62, 0.55, 0.80) * soft + vec3(0.10, 0.08, 0.14)) * pow(max(dot(d, normalize(vec3(0.35, -0.80, 0.50))), 0.0), 1.6);
    if (soft < 0.5)
    {
        vec2 q = d.xy / (max(h, 0.0) + 0.16);
        float cloud = smoothstep(0.46, 0.80, noise(q * vec2(0.55, 1.6) + u_look.x * 0.01) * 0.6 + noise(q * vec2(1.7, 4.1) + 3.0) * 0.3 + noise(q * vec2(5.0, 9.0)) * 0.1);
        c = mix(c, mix(vec3(0.30, 0.14, 0.24), vec3(1.5, 0.72, 0.40), pow(m, 3.0)), cloud * 0.8 * smoothstep(0.0, 0.10, h));
        c += vec3(3.0, 2.0, 1.1) * smoothstep(0.9988, 0.9993, m);
    }
    c += vec3(1.8, 1.0, 0.45) * pow(m, 220.0);
    return mix(vec3(0.10, 0.060, 0.075), c, smoothstep(-0.16, 0.015, h));
}

void main()
{
    vec3 d = normalize(v_world - u_eye);
    if (u_grid.w < 0.5) { gl_FragColor = vec4(sky(d, 0.0), 1.0); return; }
    vec2 p = v_world.xy;
    float far = length(p - u_eye.xy), g = noise(p * 0.7) * 0.6 + noise(p * 2.9) * 0.3 + noise(p * 11.0) * 0.1;
    float wet = smoothstep(0.30, 0.62, noise(p * 0.21 + 5.0) * 0.65 + g * 0.35);
    vec3 c = mix(vec3(0.115, 0.068, 0.058), vec3(0.20, 0.125, 0.095), g) * 0.9;
    // each helmet darkens the ground around it
    vec2 cell = p / u_grid.x + u_grid.y * 0.5, at = (fract(cell) - 0.5) * u_grid.x;
    float in_field = step(0.0, min(min(cell.x, cell.y), min(u_grid.y - cell.x, u_grid.y - cell.y)));
    c *= 1.0 - 0.75 * in_field * (1.0 - smoothstep(0.5, 1.6, length(at)));
    vec2 uv = vec2(0.5 + 0.5 * v_clip.x / v_clip.w, 0.5 - 0.5 * u_look.y * v_clip.y / v_clip.w);
    uv += (vec2(noise(p * 3.0 + u_look.x * 0.2), noise(p * 3.0 + 20.0 - u_look.x * 0.2)) - 0.5) * vec2(0.012, 0.028) * (1.5 - wet);
    float edge = pow(1.0 - max(-d.z, 0.0), 4.0);
    c = mix(c, texture2D(u_mirror, uv).rgb * vec3(0.92, 0.88, 0.90), clamp((0.16 + 0.84 * edge) * (0.35 + 0.65 * wet), 0.0, 0.92));
    c = mix(c, sky(normalize(vec3(d.xy, 0.012)), 1.0), 1.0 - exp(-max(far - 40.0, 0.0) * 0.009));
    gl_FragColor = vec4(c, 1.0);
}
