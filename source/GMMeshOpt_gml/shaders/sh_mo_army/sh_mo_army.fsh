// Polished metal at sunset
precision highp float;
varying vec3 v_normal;
varying vec3 v_world;
varying vec2 v_place;
uniform vec3 u_eye;
uniform vec3 u_level;   // the colour of its detail level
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
    vec3 n = normalize(v_normal), to = normalize(u_eye - v_world);
    if (dot(n, to) < 0.0) n = normalize(n - to * dot(n, to) * 1.02);
    float id = hash(floor(v_place * 3.0) + 0.5), high = clamp(v_world.z * 0.42, 0.0, 1.0);
    vec3 metal = id < 0.55 ? vec3(1.0, 0.72, 0.34) : (id < 0.8 ? vec3(0.98, 0.54, 0.36) : vec3(0.80, 0.84, 0.90));
    vec3 r = reflect(-to, n);
    float edge = pow(1.0 - max(dot(n, to), 0.0), 5.0);
    // the others and the floor hide the sky near the ground
    float open = smoothstep(-0.22, 0.22, r.z + high * 0.36 - 0.10);
    vec3 c = mix(vec3(0.19, 0.105, 0.10), sky(r, 1.0), open) * mix(metal, vec3(1.0), edge) * (0.45 + 0.55 * high);
    vec3 sun = normalize(SUN);
    c += metal * vec3(1.5, 0.85, 0.42) * (max(dot(n, sun), 0.0) * 0.28 + pow(max(dot(n, normalize(sun + to)), 0.0), 70.0) * 1.6) * (0.25 + 0.75 * high);
    c += metal * vec3(0.10, 0.14, 0.26) * max(n.z, 0.0);
    // the wave that shows the levels
    float far = length(v_world.xy - u_eye.xy), wave = u_look.z - far;
    float lit = max(dot(n, normalize(vec3(0.3, -0.6, 0.8))), 0.0);
    c = mix(c, u_level * (0.16 + 0.95 * lit) + 0.25 * pow(max(dot(n, normalize(vec3(0.3, -0.6, 0.8) + to)), 0.0), 30.0), smoothstep(0.0, 1.5, wave));
    c += vec3(1.0, 0.9, 0.7) * exp(-abs(wave) * 1.2) * step(0.01, u_look.z);
    c = mix(c, sky(normalize(vec3(v_world.xy - u_eye.xy, far * 0.02)), 1.0), (1.0 - exp(-max(far - 25.0, 0.0) * 0.010)) * 0.8);
    gl_FragColor = vec4(c, 1.0);
}
