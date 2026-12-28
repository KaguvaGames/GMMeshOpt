// The page "Army": 1,600 helmets of 23,358 triangles each at sunset, every one drawn twice (the wet floor mirrors them), and each time with
// the detail level that its distance allows. In between a wave shows the levels by their colours. The light is the demo's own (sh_mo_army).
// GMMESHOPT_SHOW=1 saves the page as pictures, 30 for each second, in the folder "show" of the save folder ("quick": only a few).

function DemoArmyPage(_still) constructor
{
    title = "";
    still = _still;
    show = os_browser == browser_not_a_browser ? environment_get_variable("GMMESHOPT_SHOW") : "";
    film = show != "";
    frames = 0;
    time = still ? 9 : 0;
    length = 16;
    side = 40;
    gap = 3.4;
    on = true;
    drawn = 0;
    whole = 0;
    seen = 0;
    work = 0;
    surfaces = [-1, -1];
    var _mesh = demo_helmet();
    meshopt_mesh_build_levels(_mesh, 6, 0.5);
    meshopt_mesh_optimize(_mesh);
    var _packed = meshopt_mesh_pack(_mesh);
    model = new MeshoptModel(_packed);
    meshopt_mesh_destroy(_mesh);
    meshopt_mesh_destroy(_packed);
    now = array_create(side * side, -1);
    // the matrices never change: nothing to work out while drawing
    places = [];
    for (var _j = 0; _j < side; _j++) for (var _i = 0; _i < side; _i++)
    {
        var _x = (_i - side / 2 + 0.5) * gap, _y = (_j - side / 2 + 0.5) * gap, _n = _j * side + _i;
        array_push(places, [_x, _y, matrix_build(_x, _y, -model.z + model.radius * 0.62, 0, 0, 180 + dsin(_n * 77) * 5, 1, 1, 1)]);
    }
    vertex_format_begin();
    vertex_format_add_position_3d();
    format = vertex_format_end();
    static quad = function(_b, _p) { static _order = [0, 1, 2, 2, 1, 3]; for (var _i = 0; _i < 6; _i++) vertex_position_3d(_b, _p[_order[_i]][0], _p[_order[_i]][1], _p[_order[_i]][2]); };
    ground = vertex_create_buffer();
    vertex_begin(ground, format);
    quad(ground, [[-900, -900, 0], [900, -900, 0], [-900, 900, 0], [900, 900, 0]]);
    vertex_end(ground);
    vertex_freeze(ground);
    dome = vertex_create_buffer();
    vertex_begin(dome, format);
    for (var _i = 0; _i < 24; _i++) for (var _k = -2; _k < 6; _k++)
    {
        var _p = [];
        for (var _c = 0; _c < 4; _c++) { var _u = (_i + (_c & 1)) * 15, _v = (_k + (_c >> 1)) * 15; array_push(_p, [dcos(_u) * dcos(_v) * 500, dsin(_u) * dcos(_v) * 500, dsin(_v) * 500]); }
        quad(dome, _p);
    }
    vertex_end(dome);
    vertex_freeze(dome);

    static step = function(_seconds) { if (film) time += 1 / 60; else if (!still) time += _seconds; };
    /// Where the camera is: [second, x, y, z, to x, y, z], and between them on a soft curve
    static path = function(_t)
    {
        static _keys = [[0, -0.5, -6.3, 1.75, 1.35, -1.7, 1.2], [3, -0.2, -9.5, 2.3, 0.7, 2, 1.1], [6.5, -5, -26, 7.5, 0, 6, 0.5], [9, 8, -50, 15, 0, 4, 0], [11.5, 20, -40, 10, 0, 4, 0.5], [14, 0.2, -18, 4.6, 0.6, 2, 0.8], [16, -0.5, -6.3, 1.75, 1.35, -1.7, 1.2]];
        var _i = 0, _n = array_length(_keys);
        while (_i < _n - 2 && _keys[_i + 1][0] <= _t) _i++;
        var _a = _keys[max(0, _i - 1)], _b = _keys[_i], _c = _keys[_i + 1], _d = _keys[min(_n - 1, _i + 2)], _f = clamp((_t - _b[0]) / (_c[0] - _b[0]), 0, 1), _out = [], _span = _c[0] - _b[0];
        for (var _k = 1; _k < 7; _k++)
        {
            var _m = _i == 0 ? 0 : (_c[_k] - _a[_k]) / (_c[0] - _a[0]) * _span, _o = _i == _n - 2 ? 0 : (_d[_k] - _b[_k]) / (_d[0] - _b[0]) * _span, _f2 = _f * _f, _f3 = _f2 * _f;
            array_push(_out, (2 * _f3 - 3 * _f2 + 1) * _b[_k] + (_f3 - 2 * _f2 + _f) * _m + (3 * _f2 - 2 * _f3) * _c[_k] + (_f3 - _f2) * _o);
        }
        return _out;
    };
    static army = function(_eye, _to, _height, _wave, _up, _mirrored)
    {
        // which ones are in view, sorted by level: the shader's colour changes a few times and not 1,600 times
        var _lists = [], _n = array_length(model.levels), _dx = _to[0] - _eye[0], _dy = _to[1] - _eye[1], _dz = _to[2] - _eye[2], _l = sqrt(_dx * _dx + _dy * _dy + _dz * _dz);
        for (var _i = 0; _i < _n; _i++) array_push(_lists, []);
        _dx /= _l; _dy /= _l; _dz /= _l;
        var _focal = meshopt_focal(_height, 46), _pixels = _mirrored ? 1.5 : 1, _count = side * side, _r = model.radius, _reach = 1 + 2.2, _tan = dtan(23) * 1.05, _h = sqrt(1 + _tan * _tan * (1 + 256 / 81));
        for (var _i = 0; _i < _count; _i++)
        {
            var _p = places[_i], _x = _p[0] - _eye[0], _y = _p[1] - _eye[1], _z = 1.2 - _eye[2], _along = _x * _dx + _y * _dy + _z * _dz;
            if (_along < -_r) continue;
            var _far = sqrt(_x * _x + _y * _y + _z * _z);
            if (_far > _along * _h + _r * 2.5) continue; // outside the cone around the view
            var _level = on ? model.pick(_far, _focal, _pixels, _mirrored ? -1 : now[_i]) : 0;
            if (!_mirrored) now[_i] = _level;
            array_push(_lists[_level], _i);
        }
        shader_set(sh_mo_army);
        shader_set_uniform_f(shader_get_uniform(sh_mo_army, "u_unpack"), model.unpack[0], model.unpack[1], model.unpack[2], model.unpack[3]);
        shader_set_uniform_f(shader_get_uniform(sh_mo_army, "u_eye"), _eye[0], _eye[1], _eye[2]);
        shader_set_uniform_f(shader_get_uniform(sh_mo_army, "u_look"), time, _up, _wave, _mirrored);
        var _colour = shader_get_uniform(sh_mo_army, "u_level");
        for (var _k = 0; _k < _n; _k++)
        {
            var _list = _lists[_k], _many = array_length(_list), _c = demo_level_color(_k);
            if (_many == 0) continue;
            shader_set_uniform_f(_colour, color_get_red(_c) / 255, color_get_green(_c) / 255, color_get_blue(_c) / 255);
            for (var _i = 0; _i < _many; _i++) { matrix_set(matrix_world, places[_list[_i]][2]); model.submit(-1, _k); }
            drawn += _many * model.levels[_k].triangles;
            whole += _many * model.levels[0].triangles;
            if (!_mirrored) seen += _many;
        }
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
    };
    static plain = function(_eye, _up, _floor)
    {
        shader_set(sh_mo_plain);
        shader_set_uniform_f(shader_get_uniform(sh_mo_plain, "u_eye"), _eye[0], _eye[1], _eye[2]);
        shader_set_uniform_f(shader_get_uniform(sh_mo_plain, "u_look"), time, _up, 0, 0);
        shader_set_uniform_f(shader_get_uniform(sh_mo_plain, "u_grid"), gap, side, 0, _floor);
        if (_floor) { texture_set_stage(shader_get_sampler_index(sh_mo_plain, "u_mirror"), surface_get_texture(surfaces[0])); vertex_submit(ground, pr_trianglelist, -1); }
        else { gpu_set_zwriteenable(false); matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1, 1, 1)); vertex_submit(dome, pr_trianglelist, -1); gpu_set_zwriteenable(true); }
        shader_reset();
    };
    static scene = function()
    {
        var _start = get_timer(), _w = film ? 1920 : DEMO_W, _h = film ? 1080 : DEMO_H, _t = time mod length, _p = path(_t), _eye = [_p[0], _p[1], _p[2]], _to = [_p[3], _p[4], _p[5]];
        var _wave = _t > 7 && _t < 12.5 ? (_t < 11.5 ? sqr((_t - 7) / 2.6) * 60 : lerp(180, 0, (_t - 11.5) / 1)) : 0;
        var _sizes = [_w div 2, _h div 2, _w, _h], _old = [matrix_get(matrix_view), matrix_get(matrix_projection)];
        // Direct3D and OpenGL draw surfaces the other way round
        var _up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1, _lens = matrix_build_projection_perspective_fov(_up * 46, _up * _w / _h, 0.2, 1500);
        gpu_push_state();
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(cull_noculling);
        gpu_set_blendenable(false);
        gpu_set_tex_filter(true);
        drawn = 0; whole = 0; seen = 0;
        for (var _i = 0; _i < 2; _i++)
        {
            if (surface_exists(surfaces[_i]) && surface_get_width(surfaces[_i]) != _sizes[_i * 2]) surface_free(surfaces[_i]);
            if (!surface_exists(surfaces[_i])) surfaces[_i] = surface_create(_sizes[_i * 2], _sizes[_i * 2 + 1]);
            surface_set_target(surfaces[_i]);
            draw_clear(c_black);
            var _view = matrix_build_lookat(_eye[0], _eye[1], _eye[2], _to[0], _to[1], _to[2], 0, 0, 1);
            if (_i == 0) _view = matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1), _view);
            matrix_set(matrix_projection, _lens);
            matrix_set(matrix_view, _view);
            // in the mirrored world the eye is below the floor
            var _from = [_eye[0], _eye[1], _i == 0 ? -_eye[2] : _eye[2]];
            plain(_from, _up, false);
            army(_from, _i == 0 ? [_to[0], _to[1], -_to[2]] : _to, _sizes[_i * 2 + 1], _wave, _up, _i == 0);
            if (_i == 1) plain(_from, _up, true);
            surface_reset_target();
        }
        gpu_pop_state();
        matrix_set(matrix_view, _old[0]);
        matrix_set(matrix_projection, _old[1]);
        work = lerp(work, (get_timer() - _start) / 1000, 0.1);
        if (film)
        {
            surface_set_target(surfaces[1]);
            matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1.5, 1.5, 1));
            words();
            matrix_set(matrix_world, matrix_build_identity());
            surface_reset_target();
        }
        gpu_set_blendenable(false);
        draw_surface_stretched(surfaces[1], 0, 0, DEMO_W, DEMO_H);
        gpu_set_blendenable(true);
        if (!film) return;
        if (frames mod (show == "quick" ? 60 : 2) == 0) surface_save(surfaces[1], $"show/{string_replace_all(string_format(frames div 2, 4, 0), " ", "0")}.png");
        frames++;
        if (frames >= length * 60) game_end();
    };
    static words = function()
    {
        // a dark copy under the letters: they stand on bright and dark helmets
        for (var _i = 0; _i < 4; _i++)
        {
            demo_text(28 + (_i & 1) * 3 - 1, 634 + (_i >> 1) * 3 - 1, $"{demo_count(drawn)} triangles drawn", #1a0c10, 34);
            demo_text(28 + (_i & 1) * 2 - 1, 676 + (_i >> 1) * 2 - 1, $"instead of {demo_count(whole)}: {seen} helmets in view, and their reflections", #1a0c10, 22);
        }
        demo_text(28, 634, $"{demo_count(drawn)} triangles drawn", c_white, 34);
        demo_text(28, 676, $"instead of {demo_count(whole)}: {seen} helmets in view, and their reflections", #ffd9b0, 22);
    };
    static draw = function()
    {
        if (film) return;
        words();
        demo_text(DEMO_W - 20, 676, $"{fps} frames per second, {string_format(work, 1, 1)} ms of the game's work", #ffd9b0, 20, fa_right);
        if (demo_button(DEMO_W - 200, 8, 188, 50, on ? "Levels: on" : "Levels: off", on)) on = !on;
    };
    static clean = function()
    {
        show_debug_message($"GMO: army: {fps} frames per second, {string_format(work, 1, 1)} ms of the game's work, {drawn} of {whole} triangles");
        model.destroy();
        vertex_delete_buffer(ground);
        vertex_delete_buffer(dome);
        vertex_format_delete(format);
        for (var _i = 0; _i < 2; _i++) if (surface_exists(surfaces[_i])) surface_free(surfaces[_i]);
    };
}
