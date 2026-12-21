draw_clear(#12161f);
render3d_update(1 / 60);
demo_view_begin(0, 20, 0, 0, 0, 0, 1280, 720, 12);
for (var _i = 0; _i < 2; _i++)
{
    var _m = gltf[_i], _s = 1.2 / _m.radius, _n = array_length(_m.levels);
    for (var _k = 0; _k < _n; _k++)
    {
        demo_shader(demo_level_color(_k));
        matrix_set(matrix_world, matrix_multiply(matrix_build(-_m.x, -_m.y, -_m.z, 0, 0, 0, 1, 1, 1), matrix_build((_k - 2) * 2.05 + (_i == 0 ? -5.3 : 5.3), 0, 2.9, 0, 0, _i == 0 ? 0 : 60, _s, _s, _s)));
        _m.submit(-1, _k);
    }
}
demo_view_end();
