// The demo's buttons and texts, its 3D view and its models. The pages are in scr_mo_pages, the autotest in scr_mo_tests.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the Android and iOS scripts turn it on: there are no environment variables
#macro Autotest:DEMO_AUTOTEST true // the configuration Autotest does too
#macro DEMO_BACK #12161f
#macro DEMO_PANEL #1b2230
#macro DEMO_LINE #2d3850
#macro DEMO_TEXT #e8eef8
#macro DEMO_SOFT #8b9ab5
#macro DEMO_HOT #ffb454
#macro DEMO_COOL #5cc8ff
#macro DEMO_GOOD #7bdc9a
#macro DEMO_BAD #ff7a7a

/// @param {Real} _size height of the letters' line in pixels
function demo_text(_x, _y, _text, _color = DEMO_TEXT, _size = 24, _align = fa_left)
{
    draw_set_font(fnt_mo);
    draw_set_halign(_align);
    var _s = _size / 32;
    draw_text_transformed_color(_x, _y, _text, _s, _s, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_round(_x, _y, _w, _h, _color, _r = 12)
{
    draw_roundrect_color_ext(_x, _y, _x + _w - 1, _y + _h - 1, _r, _r, _color, _color, false);
}
function demo_dot(_x, _y, _r, _color) { draw_circle_color(_x, _y, _r, _color, _color, false); }
function demo_mouse_in(_x, _y, _w, _h)
{
    return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
}
/// A button: true when it was clicked or touched just now
function demo_button(_x, _y, _w, _h, _text, _lit = false, _size = 24)
{
    var _over = demo_mouse_in(_x, _y, _w, _h);
    demo_round(_x, _y, _w, _h, _lit ? #2c6e93 : (_over ? #35435f : #27324a));
    demo_text(_x + _w / 2, _y + _h / 2 - _size * 0.68, _text, _lit ? c_white : DEMO_TEXT, _size, fa_center);
    return _over && mouse_check_button_pressed(mb_left) && !obj_mo_app.autotest;
}
/// A slider. Returns the value it has now
function demo_slider(_key, _x, _y, _w, _name, _value, _low, _high, _digits = 2)
{
    static _held = "";
    if (!mouse_check_button(mb_left)) _held = "";
    if (mouse_check_button_pressed(mb_left) && demo_mouse_in(_x - 10, _y, _w + 20, 56) && !obj_mo_app.autotest) _held = _key;
    if (_held == _key) _value = lerp(_low, _high, clamp((device_mouse_x_to_gui(0) - _x) / _w, 0, 1));
    var _at = _x + _w * clamp((_value - _low) / (_high - _low), 0, 1);
    demo_text(_x, _y, _name, DEMO_SOFT, 20);
    demo_text(_x + _w, _y, string_format(_value, 1, _digits), DEMO_TEXT, 20, fa_right);
    demo_round(_x, _y + 36, _w, 8, DEMO_LINE, 6);
    demo_round(_x, _y + 36, max(8, _at - _x), 8, DEMO_COOL, 6);
    demo_dot(_at, _y + 40, 11, c_white);
    return _value;
}
/// 23,358
function demo_count(_n)
{
    var _t = string_format(_n, 1, 0), _out = "";
    while (string_length(_t) > 3)
    {
        _out = "," + string_copy(_t, string_length(_t) - 2, 3) + _out;
        _t = string_copy(_t, 1, string_length(_t) - 3);
    }
    return _t + _out;
}
/// 12.3 KB
function demo_bytes(_n)
{
    if (_n < 1000) return $"{round(_n)} bytes";
    if (_n < 1000000) return string_format(_n / 1000, 1, 1) + " KB";
    return string_format(_n / 1000000, 1, 2) + " MB";
}

// ------------------------------------------------------------------------------------------------------------------- models

/// Vertices of the generated model: position, normal, colour, texture coordinate
function demo_format()
{
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        _format = vertex_format_end();
    }
    return _format;
}
/// A bumpy ball of 6 x n x n squares, made with + - * / and square roots only: those give the same numbers on every platform
/// @returns {Real} a mesh
function demo_ball(_n)
{
    var _side = _n + 1, _count = 6 * _side * _side, _v = buffer_create(_count * 36, buffer_fixed, 4), _t = buffer_create(36 * _n * _n * 4, buffer_fixed, 4);
    for (var _f = 0; _f < 6; _f++)
    {
        for (var _j = 0; _j <= _n; _j++) for (var _i = 0; _i <= _n; _i++)
        {
            var _a = _i / _n * 2 - 1, _b = _j / _n * 2 - 1, _s = _f mod 2 == 0 ? 1 : -1;
            var _x = _s, _y = _a, _z = _b;
            if (_f div 2 == 1) { _x = _b; _y = _s; _z = _a; }
            if (_f div 2 == 2) { _x = _a; _y = _b; _z = _s; }
            var _l = 1 / sqrt(_x * _x + _y * _y + _z * _z);
            _x *= _l;
            _y *= _l;
            _z *= _l;
            var _r = 1 + 0.6 * _x * _y * _z + 0.25 * (_x * _x - _y * _y) * _z * _z;
            buffer_write(_v, buffer_f32, _x * _r);
            buffer_write(_v, buffer_f32, _y * _r);
            buffer_write(_v, buffer_f32, _z * _r);
            buffer_write(_v, buffer_f32, _x);
            buffer_write(_v, buffer_f32, _y);
            buffer_write(_v, buffer_f32, _z);
            buffer_write(_v, buffer_u32, $ff000000 + _f * 40);
            buffer_write(_v, buffer_f32, _i / _n);
            buffer_write(_v, buffer_f32, _j / _n);
        }
        for (var _j = 0; _j < _n; _j++) for (var _i = 0; _i < _n; _i++)
        {
            // the outside is clockwise in GameMaker's 3D view
            var _p = _f * _side * _side + _j * _side + _i, _q = _p + 1, _u = _p + _side, _w = _u + 1;
            var _even = _f mod 2 == 0;
            buffer_write(_t, buffer_u32, _p);
            buffer_write(_t, buffer_u32, _even ? _q : _w);
            buffer_write(_t, buffer_u32, _even ? _w : _q);
            buffer_write(_t, buffer_u32, _p);
            buffer_write(_t, buffer_u32, _even ? _w : _u);
            buffer_write(_t, buffer_u32, _even ? _u : _w);
        }
    }
    var _mesh = meshopt_mesh_create_indexed(_v, 0, _count, demo_format(), _t, 0, 36 * _n * _n, MeshoptIndex.U32);
    buffer_delete(_v);
    buffer_delete(_t);
    return _mesh;
}
function demo_helmet() { return meshopt_mesh_load_file("meshopt_demo/helmet.gmo"); }

// ----------------------------------------------------------------------------------------------------------------- 3D view

/// Sets the shader for a mesh. _unpack: undefined, or of a packed mesh
function demo_shader(_color, _light = 1, _unpack = undefined, _work = 0)
{
    static _lit = [shader_get_uniform(sh_mo_lit, "u_colour"), shader_get_uniform(sh_mo_lit, "u_eye")];
    static _packed = [shader_get_uniform(sh_mo_packed, "u_colour"), shader_get_uniform(sh_mo_packed, "u_eye"), shader_get_uniform(sh_mo_packed, "u_unpack")];
    var _u = _unpack == undefined ? _lit : _packed;
    shader_set(_unpack == undefined ? sh_mo_lit : sh_mo_packed);
    shader_set_uniform_f(_u[0], color_get_red(_color) / 255, color_get_green(_color) / 255, color_get_blue(_color) / 255, _light);
    shader_set_uniform_f(_u[1], global.demo_eye[0], global.demo_eye[1], global.demo_eye[2], _work);
    if (_unpack != undefined) shader_set_uniform_f(_u[2], _unpack[0], _unpack[1], _unpack[2], _unpack[3]);
}
/// Starts drawing in 3D, z up. _height: 0 = perspective, or the units that fit in the view from top to bottom
function demo_view_begin(_x, _y, _z, _tx, _ty, _tz, _w, _h, _height = 0)
{
    static _camera = camera_create();
    gpu_push_state();
    global.demo_view = [matrix_get(matrix_view), matrix_get(matrix_projection)];
    var _d = point_distance_3d(_x, _y, _z, _tx, _ty, _tz);
    global.demo_eye = [(_x - _tx) / _d, (_y - _ty) / _d, (_z - _tz) / _d];
    camera_set_view_mat(_camera, matrix_build_lookat(_x, _y, _z, _tx, _ty, _tz, 0, 0, 1));
    camera_set_proj_mat(_camera, _height > 0 ? matrix_build_projection_ortho(_height * _w / _h, -_height, 0.01, _d * 4) : matrix_build_projection_perspective_fov(-50, -_w / _h, 0.1, 1000));
    camera_apply(_camera);
    gpu_set_ztestenable(true);
    gpu_set_zwriteenable(true);
    gpu_set_cullmode(cull_counterclockwise);
}
function demo_view_end()
{
    shader_reset();
    matrix_set(matrix_world, matrix_build_identity());
    matrix_set(matrix_view, global.demo_view[0]);
    matrix_set(matrix_projection, global.demo_view[1]);
    gpu_pop_state();
}
/// The colors of the levels, the full mesh first
function demo_level_color(_level)
{
    static _colors = [ #c9d3e4, #7bdc9a, #5cc8ff, #ffb454, #ff7a7a, #c39bff, #f3e36b, #8b9ab5];
    return _colors[min(_level, 7)];
}
