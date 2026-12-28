// Packed vertices (12 bytes), as in sh_mo_packed. Everything is drawn once more upside down for the floor's reflection
attribute vec4 in_Colour0;
attribute vec4 in_Colour1;
uniform vec4 u_unpack;
varying vec3 v_normal;
varying vec3 v_world;
varying vec2 v_place;
float word(vec2 c) { return (floor(c.x * 255.0 + 0.5) + floor(c.y * 255.0 + 0.5) * 256.0) / 65535.0; }
vec3 unpack_normal(vec2 c)
{
    vec2 p = c * (255.0 / 127.0) - 1.0;
    vec3 n = vec3(p, 1.0 - abs(p.x) - abs(p.y));
    float t = max(-n.z, 0.0);
    n.x += n.x >= 0.0 ? -t : t;
    n.y += n.y >= 0.0 ? -t : t;
    return normalize(n);
}
void main()
{
    vec4 p = vec4(vec3(word(in_Colour0.rg), word(in_Colour0.ba), word(in_Colour1.rg)) * u_unpack.w + u_unpack.xyz, 1.0);
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(unpack_normal(in_Colour1.ba), 0.0)).xyz;
    v_world = (gm_Matrices[MATRIX_WORLD] * p).xyz;
    v_place = (gm_Matrices[MATRIX_WORLD] * vec4(0.0, 0.0, 0.0, 1.0)).xy;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * p;
}
