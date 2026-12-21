// The packed vertices of meshopt_mesh_pack: every attribute is 4 bytes, and is read as a colour
attribute vec4 in_Colour0; // x, y
attribute vec4 in_Colour1; // z, normal

uniform vec4 u_unpack;     // x, y, z, scale: the first four numbers of "unpack"

varying vec3 v_normal;

// 16 bits, as 0 to 1. For a texture coordinate: vec2(word(in_Colour2.rg), word(in_Colour2.ba)) * unpack[6, 7] + unpack[4, 5]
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
    vec3 p = vec3(word(in_Colour0.rg), word(in_Colour0.ba), word(in_Colour1.rg)) * u_unpack.w + u_unpack.xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(p, 1.0);
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(unpack_normal(in_Colour1.ba), 0.0)).xyz;
}
