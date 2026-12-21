varying vec3 v_normal;

uniform vec4 u_colour; // a: how much light counts (0 = lines)
uniform vec4 u_eye;    // direction to the camera; w: extra work for each pixel, for the speed page

void main()
{
    vec3 n = normalize(v_normal);
    float sun = max(dot(n, normalize(vec3(0.45, 0.75, 0.6))), 0.0);
    float fill = max(dot(n, normalize(vec3(-0.8, 0.3, 0.1))), 0.0);
    float shine = pow(max(dot(n, normalize(normalize(vec3(0.45, 0.75, 0.6)) + u_eye.xyz)), 0.0), 40.0);
    vec3 light = mix(vec3(0.20, 0.21, 0.25), vec3(0.36, 0.40, 0.48), 0.5 + 0.5 * n.z) + vec3(0.80, 0.76, 0.68) * sun + vec3(0.10, 0.16, 0.26) * fill;
    vec3 c = u_colour.rgb * mix(vec3(1.0), light, u_colour.a) + vec3(0.35) * shine * u_colour.a;
    if (u_eye.w > 0.0)
    {
        float s = 0.0;
        for (int i = 0; i < 60; i++) s += sin(n.x * float(i) + s) * cos(n.y * float(i) - s);
        c += s * 0.0001;
    }
    gl_FragColor = vec4(c, 1.0);
}
