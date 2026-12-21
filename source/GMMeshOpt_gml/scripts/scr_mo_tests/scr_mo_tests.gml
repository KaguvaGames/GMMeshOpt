// The self-test: every function, wrong input, damaged files, work in the background, and pictures of the same mesh in different
// forms. The checksums are the same on every platform. mo_tests_step does a little of it in each frame.

#macro MO_CHECKS 370 // all checks of the self-test

function mo_tests_start()
{
    global.mo_state = {
        lines: [], passed: 0, failed: 0, bad: 0, done: false, part: "", index: -1, at: 0, steps: [], wait: undefined, since: 0, seed: 1, shared: {}, began: current_time,
        parts: [
            ["Basics", mo_basics], ["Vertex formats", mo_formats], ["Making meshes", mo_making], ["Order and output", mo_order], ["Detail levels", mo_levels],
            ["Small numbers", mo_numbers], ["Files", mo_files], ["Raw data", mo_raw], ["A real model", mo_model], ["Wrong input", mo_wrong], ["In the background", mo_background],
            ["Picking levels", mo_picking], ["Drawing", mo_drawing], ["Nothing left over", mo_left]]
    };
}
function mo_tests_step()
{
    var _t = global.mo_state;
    if (_t.done) return;
    if (_t.wait != undefined)
    {
        var _ready = _t.wait();
        if (!_ready && current_time - _t.since < 120000) return;
        mo_ok(_ready, "waited 2 minutes in vain");
        _t.wait = undefined;
    }
    var _began = current_time;
    while (_t.wait == undefined && current_time - _began < 12)
    {
        if (_t.at < array_length(_t.steps))
        {
            var _step = _t.steps[_t.at];
            _t.at++;
            _step();
            continue;
        }
        if (_t.index >= 0) mo_log($"{_t.part}: {_t.failed == _t.bad ? "ok" : "FAILED"}");
        _t.index++;
        if (_t.index >= array_length(_t.parts))
        {
            _t.done = true;
            mo_log($"{_t.passed} passed, {_t.failed} failed, {(current_time - _t.began) div 1000} seconds");
            return;
        }
        _t.part = _t.parts[_t.index][0];
        _t.bad = _t.failed;
        _t.at = 0;
        _t.steps = [_t.parts[_t.index][1]];
    }
}
function mo_log(_line)
{
    array_push(global.mo_state.lines, _line);
    show_debug_message("GMO: " + _line);
}
function mo_ok(_good, _what)
{
    if (_good)
    {
        global.mo_state.passed++;
        return true;
    }
    global.mo_state.failed++;
    if (global.mo_state.failed - global.mo_state.bad <= 20) mo_log($"  FAILED {global.mo_state.part}: {_what}   [{meshopt_last_error()}]");
    return false;
}
function mo_same(_value, _expected, _what) { return mo_ok(is_array(_expected) ? is_array(_value) && array_equals(_value, _expected) : _value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function mo_near(_value, _expected, _what, _far = 0.0001) { return mo_ok(abs(_value - _expected) <= _far, $"{_what}: {string_format(_value, 1, 7)}, expected {string_format(_expected, 1, 7)}"); }
/// _value is this MeshoptError, and the extension says so in words too
function mo_error(_value, _expected, _what)
{
    var _code = meshopt_last_error_code();
    return mo_ok(!is_struct(_value) && !is_undefined(_value) && _value == _expected && _code == _expected && meshopt_last_error() != "", $"{_what}: {_value}, code {_code}, expected {_expected}");
}
/// undefined, and the same
function mo_nothing(_value, _expected, _what)
{
    var _code = meshopt_last_error_code();
    return mo_ok(is_undefined(_value) && _code == _expected && meshopt_last_error() != "", $"{_what}: {_value}, code {_code}, expected {_expected}");
}
/// Another step of this part, in a later frame perhaps
function mo_then(_step) { array_push(global.mo_state.steps, _step); }
/// The next step waits until this returns true
function mo_until(_test)
{
    global.mo_state.wait = _test;
    global.mo_state.since = current_time;
}
/// Random whole numbers 0 to _n - 1, the same on every platform
function mo_random(_n)
{
    global.mo_state.seed = (global.mo_state.seed * 16807) mod 2147483647;
    return global.mo_state.seed mod _n;
}
/// The bytes are the known ones. Deletes the buffer
function mo_hash(_name, _b)
{
    if (is_numeric(_b) && _b < 0) return mo_ok(false, $"{_name}: error {_b}");
    var _size = buffer_get_size(_b), _md5 = $"{_size} {buffer_md5(_b, 0, _size)}", _known = mo_known();
    buffer_delete(_b);
    var _expected = _known[$ _name] ?? "nothing";
    if (_md5 != _expected) mo_log($"  hash \"{_name}\": \"{_md5}\",");
    return mo_same(_md5, _expected, _name);
}
/// The smallest number of the bytes, for a whole mesh
function mo_print(_mesh)
{
    var _b = meshopt_mesh_save(_mesh), _md5 = buffer_md5(_b, 0, buffer_get_size(_b));
    buffer_delete(_b);
    return _md5;
}
function mo_ball() { return demo_ball(12); }

// -------------------------------------------------------------------------------------------------------------------- parts

function mo_basics()
{
    mo_same(meshopt_get_version(), "GMMeshOpt 1.0.0", "version");
    mo_same(meshopt_library_version(), "1.3", "meshoptimizer");
    mo_ok(meshopt_is_ready(), "ready");
    mo_same(meshopt_get_mesh_count(), 0, "no mesh yet");
    mo_ok(!meshopt_mesh_exists(1), "mesh 1 does not exist");
    mo_error(meshopt_mesh_destroy(1), MeshoptError.InvalidHandle, "destroy nothing");
    var _m = mo_ball();
    mo_ok(_m > 0, "a mesh");
    mo_same($"{meshopt_last_error_code()} {meshopt_last_error()}", "0 ", "no error after a call that worked");
    mo_ok(meshopt_mesh_exists(_m), "it exists");
    mo_same(meshopt_get_mesh_count(), 1, "one mesh");
    var _c = meshopt_mesh_copy(_m);
    mo_ok(_c > 0 && _c != _m, "a copy");
    mo_same(mo_print(_c), mo_print(_m), "the copy is the same");
    mo_same(meshopt_mesh_destroy(_m), 0, "destroy");
    mo_ok(!meshopt_mesh_exists(_m) && meshopt_mesh_exists(_c), "only the copy is left");
    meshopt_shutdown();
    mo_same(meshopt_get_mesh_count(), 0, "shutdown destroys all");
    _m = mo_ball();
    mo_ok(_m > _c, "works again after shutdown, and numbers are not used twice");
    meshopt_mesh_destroy(_m);
}

function mo_formats()
{
    mo_same(meshopt_layout_from_format(demo_format()), [36, 0, 3, 0, 1, 3, 12, 2, 5, 24, 3, 2, 28], "of the demo's format");
    mo_same(meshopt_layout_create([[MeshoptAttribute.Position, MeshoptType.Float3], [MeshoptAttribute.Colour, MeshoptType.Bytes4], [MeshoptAttribute.Texcoord, MeshoptType.Float2]]), [24, 0, 3, 0, 2, 5, 12, 3, 2, 16], "made by hand");
    vertex_format_begin();
    vertex_format_add_position();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    var _flat = vertex_format_end();
    mo_same(meshopt_layout_from_format(_flat), [20, 0, 2, 0, 2, 5, 8, 3, 2, 12], "2D");
    vertex_format_delete(_flat);
    // bones, weights, a tangent and a second texture coordinate
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
    vertex_format_add_texcoord();
    vertex_format_add_colour();
    vertex_format_add_custom(vertex_type_float4, vertex_usage_texcoord);
    vertex_format_add_custom(vertex_type_float1, vertex_usage_texcoord);
    var _all = vertex_format_end();
    mo_same(meshopt_layout_from_format(_all), [84, 0, 3, 0, 1, 3, 12, 2, 5, 24, 3, 2, 28, 4, 4, 36, 3, 2, 52, 4, 5, 60, 4, 4, 64, 4, 1, 80], "with bones");
    // one triangle through it, and back
    var _b = buffer_create(84 * 3, buffer_fixed, 4);
    for (var _i = 0; _i < 63; _i++) buffer_write(_b, buffer_f32, (_i * _i) mod 17);
    var _m = meshopt_mesh_create(_b, _all);
    mo_ok(_m > 0, "a mesh with bones");
    mo_same(meshopt_mesh_get_layout(_m), meshopt_layout_from_format(_all), "its layout");
    var _f = meshopt_mesh_get_format(_m);
    mo_same(meshopt_layout_from_format(_f), meshopt_layout_from_format(_all), "its format is the same");
    mo_ok(meshopt_mesh_get_format(_m) == _f, "and there is only one");
    var _out = meshopt_mesh_to_buffer(_m);
    mo_same(buffer_md5(_out, 0, 252), buffer_md5(_b, 0, 252), "all bytes come back");
    buffer_delete(_out);
    buffer_delete(_b);
    vertex_format_delete(_all);
    var _p = meshopt_mesh_pack(_m);
    mo_same(meshopt_mesh_get_layout(_p), [60, 0, 5, 0, 1, 5, 4, 2, 5, 8, 3, 5, 12, 4, 4, 16, 3, 5, 32, 4, 5, 36, 4, 4, 40, 4, 1, 56], "packed");
    meshopt_mesh_destroy(_p);
    meshopt_mesh_destroy(_m);
    mo_nothing(meshopt_mesh_get_layout(_m), MeshoptError.InvalidHandle, "layout of nothing");
    mo_same(meshopt_layout_from_format(demo_format())[0], 36, "still there");
}

function mo_making()
{
    var _m = mo_ball(), _i = meshopt_mesh_get_info(_m);
    mo_same($"{_i.vertices} {_i.stride} {_i.levels} {_i.triangles} {_i.source_vertices} {_i.dropped}", "1014 36 1 1728 1014 0", "the ball");
    mo_ok(!_i.busy && !_i.packed && array_length(_i.unpack) == 0, "neither busy nor packed");
    mo_same(array_length(_i.bounds), 6, "bounds");
    mo_near(_i.bounds[0], -1.0301, "lowest x", 0.05);
    mo_near(_i.bounds[3], 1.0301, "highest x", 0.05);
    // through plain triangles and back
    var _list = meshopt_mesh_to_buffer(_m), _f = demo_format();
    mo_same(buffer_get_size(_list), 1728 * 3 * 36, "bytes of the triangles");
    mo_same(buffer_get_used_size(_list), 1728 * 3 * 36, "used size");
    var _n = meshopt_mesh_create(_list, _f);
    _i = meshopt_mesh_get_info(_n);
    mo_same($"{_i.vertices} {_i.triangles} {_i.source_vertices}", "1014 1728 5184", "equal vertices are found");
    var _again = meshopt_mesh_to_buffer(_n);
    mo_same(buffer_md5(_again, 0, buffer_get_size(_again)), buffer_md5(_list, 0, buffer_get_size(_list)), "and the triangles stay the same");
    buffer_delete(_again);
    meshopt_mesh_destroy(_n);
    // a part of a buffer
    _n = meshopt_mesh_create(_list, meshopt_layout_from_format(_f), 36 * 3 * 100, 3 * 200);
    mo_same(meshopt_mesh_get_info(_n).triangles, 200, "200 triangles from the middle");
    _again = meshopt_mesh_to_buffer(_n);
    mo_same(buffer_md5(_again, 0, 21600), buffer_md5(_list, 10800, 21600), "the right ones");
    buffer_delete(_again);
    meshopt_mesh_destroy(_n);
    // a vertex buffer
    var _vb = vertex_create_buffer_from_buffer(_list, _f);
    _n = meshopt_mesh_create_from_vertex_buffer(_vb, _f);
    mo_same(_n > 0 ? meshopt_mesh_get_info(_n).vertices : _n, 1014, "from a vertex buffer");
    if (_n > 0) meshopt_mesh_destroy(_n);
    vertex_delete_buffer(_vb);
    // strips
    meshopt_mesh_optimize(_m);
    var _strip = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Strip);
    _n = meshopt_mesh_create(_strip, _f, 0, -1, pr_trianglestrip);
    _i = meshopt_mesh_get_info(_n);
    mo_same($"{_i.vertices} {_i.triangles}", "1014 1728", "from a strip");
    mo_ok(_i.dropped > 0, $"the joints of the strip go: {_i.dropped}");
    buffer_delete(_strip);
    meshopt_mesh_destroy(_n);
    // with indices, 16 and 32 bits
    var _v = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Vertices), _16 = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Indices16), _32 = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Indices32);
    mo_same($"{buffer_get_size(_v)} {buffer_get_size(_16)} {buffer_get_size(_32)}", $"{1014 * 36} {5184 * 2} {5184 * 4}", "sizes");
    var _a = meshopt_mesh_create_indexed(_v, 0, 1014, _f, _16, 0, 5184, MeshoptIndex.U16), _b = meshopt_mesh_create_indexed(_v, 0, 1014, _f, _32, 0, 5184, MeshoptIndex.U32);
    mo_ok(_a > 0 && _b > 0, "both kinds of indices");
    mo_same(mo_print(_a), mo_print(_b), "are the same mesh");
    mo_same(mo_print(_a), mo_print(_m), "as the one they came from");
    meshopt_mesh_destroy(_a);
    meshopt_mesh_destroy(_b);
    buffer_delete(_v);
    buffer_delete(_16);
    buffer_delete(_32);
    // triangles without a surface
    var _t = buffer_create(36 * 6, buffer_fixed, 4);
    buffer_copy(_list, 0, 108, _t, 0);
    buffer_copy(_list, 0, 36, _t, 108);
    buffer_copy(_list, 0, 36, _t, 144);
    buffer_copy(_list, 36, 36, _t, 180);
    _n = meshopt_mesh_create(_t, _f);
    _i = meshopt_mesh_get_info(_n);
    mo_same($"{_i.vertices} {_i.triangles} {_i.dropped}", "3 1 1", "a triangle with two equal corners is left out");
    meshopt_mesh_destroy(_n);
    buffer_delete(_t);
    buffer_delete(_list);
    meshopt_mesh_destroy(_m);
}

function mo_order()
{
    var _m = mo_ball(), _s = meshopt_mesh_get_stats(_m, 0);
    mo_same($"{_s.triangles} {_s.vertices} {_s.list_vertices} {_s.list_bytes} {_s.indexed_bytes}", $"1728 1014 5184 186624 {1014 * 36 + 5184 * 2}", "numbers before");
    mo_hash("ball list", meshopt_mesh_to_buffer(_m));
    mo_same(meshopt_mesh_optimize(_m, MeshoptOptimize.Cache), 0, "optimise for the cache");
    var _c = meshopt_mesh_get_stats(_m, 0);
    mo_ok(_c.transforms_per_triangle < _s.transforms_per_triangle, $"{_s.transforms_per_triangle} to {_c.transforms_per_triangle} vertices for a triangle");
    mo_hash("ball cache list", meshopt_mesh_to_buffer(_m));
    mo_same(meshopt_mesh_optimize(_m), 0, "optimise all");
    var _a = meshopt_mesh_get_stats(_m, 0);
    mo_ok(_a.overdraw >= 1 && _a.overdraw < 1.5, $"overdraw {_a.overdraw}");
    mo_ok(_a.overfetch <= _s.overfetch, $"overfetch {_s.overfetch} to {_a.overfetch}");
    mo_ok(_a.strip_vertices < 1728 * 1.6 && _a.strip_bytes == _a.strip_vertices * 36, $"a strip of {_a.strip_vertices} vertices");
    mo_near(_a.transforms_per_vertex, _a.transforms_per_triangle * 1728 / 1014, "both ways to count", 0.01);
    mo_hash("ball all list", meshopt_mesh_to_buffer(_m));
    mo_hash("ball strip", meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Strip));
    mo_hash("ball lines", meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Lines));
    mo_hash("ball vertices", meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Vertices));
    mo_hash("ball indices 16", meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Indices16));
    mo_hash("ball indices 32", meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Indices32));
    // into a buffer that is there
    var _b = buffer_create(5184 * 2 + 10, buffer_fixed, 1), _one = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Indices16);
    mo_same(meshopt_mesh_write(_m, 0, MeshoptOutput.Indices16, _b, 10), 10368, "write into a buffer");
    mo_same(buffer_md5(_b, 10, 10368), buffer_md5(_one, 0, 10368), "the same bytes");
    mo_error(meshopt_mesh_write(_m, 0, MeshoptOutput.Indices16, _b, 11), MeshoptError.BufferTooSmall, "one byte too few");
    mo_error(meshopt_mesh_write(_m, 0, MeshoptOutput.Indices16, _b, -1), MeshoptError.InvalidArgument, "a negative offset");
    buffer_delete(_b);
    buffer_delete(_one);
    meshopt_mesh_destroy(_m);
}

function mo_levels()
{
    var _m = mo_ball();
    mo_same(meshopt_mesh_level_count(_m), 1, "one level at first");
    var _made = meshopt_mesh_build_levels(_m, 5, 0.5);
    mo_same(_made, 5, "levels made");
    mo_same(meshopt_mesh_level_count(_m), _made + 1, "and the full one");
    var _last = meshopt_mesh_get_level(_m, 0), _text = $"{_last.triangles}";
    mo_same($"{_last.vertices} {_last.error}", "1014 0", "level 0");
    for (var _i = 1; _i <= _made; _i++)
    {
        var _l = meshopt_mesh_get_level(_m, _i);
        mo_ok(_l.triangles < _last.triangles * 0.75 && _l.triangles >= _last.triangles * 0.4, $"level {_i}: {_l.triangles} of {_last.triangles}");
        mo_ok(_l.error >= _last.error && _l.error < 0.5, $"level {_i}: error {_l.error}");
        mo_ok(_l.vertices < _last.vertices, $"level {_i}: {_l.vertices} vertices");
        _text += $" {_l.triangles}";
        _last = _l;
    }
    mo_log($"  triangles: {_text}, error of the last {string_format(_last.error, 1, 5)}");
    meshopt_mesh_optimize(_m);
    mo_same(meshopt_mesh_get_info(_m).vertices, 1014, "all levels share the vertices");
    for (var _i = 1; _i <= _made; _i++) mo_hash($"level {_i}", meshopt_mesh_to_buffer(_m, _i));
    mo_hash("level 3 strip", meshopt_mesh_to_buffer(_m, 3, MeshoptOutput.Strip));
    mo_same(meshopt_mesh_remove_levels(_m, 3), 0, "remove some");
    mo_same(meshopt_mesh_level_count(_m), 3, "two and the full one are left");
    mo_same(meshopt_mesh_remove_levels(_m, 1), 0, "remove all");
    mo_error(meshopt_mesh_remove_levels(_m, 0), MeshoptError.InvalidArgument, "the full mesh stays");
    // single levels
    mo_same(meshopt_mesh_simplify(_m, 600), 1, "one level");
    var _l = meshopt_mesh_get_level(_m, 1);
    mo_ok(_l.triangles <= 602 && _l.triangles > 500, $"{_l.triangles} triangles, 600 wanted");
    mo_same(meshopt_mesh_simplify(_m, 0, { error: 0.01 }), 2, "as few as an error allows");
    _l = meshopt_mesh_get_level(_m, 2);
    mo_ok(_l.error <= 0.0101 && _l.triangles < 1500, $"{_l.triangles} triangles, error {_l.error}");
    mo_same(meshopt_mesh_simplify(_m, 300, { from_level: 1 }), 3, "from a level");
    mo_ok(meshopt_mesh_get_level(_m, 3).error >= meshopt_mesh_get_level(_m, 1).error, "its error counts too");
    mo_same(meshopt_mesh_simplify(_m, 60, { flags: MeshoptSimplify.Sloppy }), 4, "sloppy");
    _l = meshopt_mesh_get_level(_m, 4);
    mo_ok(_l.triangles <= 60 && _l.triangles > 0, $"sloppy: {_l.triangles}");
    mo_same(meshopt_mesh_simplify(_m, 600, { flags: MeshoptSimplify.Prune + MeshoptSimplify.Regular + MeshoptSimplify.Permissive, normal: 1, colour: 1, texcoord: 0.2 }), 5, "other options");
    for (var _i = 1; _i <= 5; _i++) mo_hash($"single {_i}", meshopt_mesh_to_buffer(_m, _i));
    // open edges
    var _list = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.List), _half = meshopt_mesh_create(_list, demo_format(), 0, 288 * 3);
    buffer_delete(_list);
    mo_ok(_half > 0, "a part with open edges");
    mo_same(meshopt_mesh_simplify(_half, 20, { flags: MeshoptSimplify.LockBorder }), 1, "locked border");
    mo_same(meshopt_mesh_simplify(_half, 20), 2, "free border");
    mo_ok(meshopt_mesh_get_level(_half, 1).triangles > meshopt_mesh_get_level(_half, 2).triangles, $"{meshopt_mesh_get_level(_half, 1).triangles} against {meshopt_mesh_get_level(_half, 2).triangles}");
    meshopt_mesh_destroy(_half);
    mo_then(mo_flat);
    meshopt_mesh_destroy(_m);
}

/// Flat shading: each triangle has a normal of its own, so no triangle shares a vertex with another
function mo_flat()
{
    var _m = demo_ball(6), _b = meshopt_mesh_to_buffer(_m);
    meshopt_mesh_destroy(_m);
    for (var _t = 0; _t < 432; _t++) for (var _c = 0; _c < 3; _c++)
    {
        var _n = buffer_peek(_b, _t * 108 + 12 + _c * 4, buffer_f32) + _t * 0.0001;
        for (var _v = 0; _v < 3; _v++) buffer_poke(_b, _t * 108 + _v * 36 + 12 + _c * 4, buffer_f32, _n);
    }
    _m = meshopt_mesh_create(_b, demo_format());
    buffer_delete(_b);
    var _s = meshopt_mesh_get_stats(_m, 0);
    mo_same(_s.vertices, 1296, "flat: nothing is shared");
    mo_ok(_s.strip_bytes > _s.list_bytes, $"flat: a strip is larger: {_s.strip_bytes} against {_s.list_bytes}");
    var _model = new MeshoptModel(_m, demo_format());
    mo_ok(_model.primitive == pr_trianglelist && _model.bytes == _s.list_bytes, "so the model takes a list");
    _model.destroy();
    mo_same(meshopt_mesh_build_levels(_m, 3, 0.5), 0, "flat: no levels by default");
    var _made = meshopt_mesh_build_levels(_m, 3, 0.5, { flags: MeshoptSimplify.Prune + MeshoptSimplify.Permissive, normal: 0.1 });
    mo_ok(_made >= 1, $"flat: {_made} levels when it may cross hard edges, the last with {meshopt_mesh_get_level(_m, max(_made, 0)).triangles} triangles");
    mo_log($"  flat shading: {_made} levels, {meshopt_mesh_get_level(_m, max(_made, 0)).triangles} triangles in the last");
    if (_made > 0) mo_hash("flat last", meshopt_mesh_to_buffer(_m, _made));
    meshopt_mesh_destroy(_m);
}

function mo_numbers()
{
    var _m = mo_ball();
    meshopt_mesh_build_levels(_m, 2, 0.5);
    meshopt_mesh_optimize(_m);
    var _p = meshopt_mesh_pack(_m), _i = meshopt_mesh_get_info(_p), _o = meshopt_mesh_get_info(_m);
    mo_ok(_i.packed && _i.stride == 16 && _i.levels == 3 && _i.triangles == 1728, $"packed: {_i.stride} bytes, {_i.levels} levels");
    mo_same(array_length(_i.unpack), 8, "eight numbers for the shader");
    for (var _k = 0; _k < 6; _k++) mo_near(_i.bounds[_k], _o.bounds[_k], $"bound {_k}", 0.0001);
    mo_near(_i.unpack[0], _o.bounds[0], "the lowest x");
    mo_same($"{_i.unpack[4]} {_i.unpack[5]} {_i.unpack[6]} {_i.unpack[7]}", "0 0 1 1", "texture coordinates");
    // unpack a few by hand, as a shader does
    var _a = meshopt_mesh_to_buffer(_m, 0), _b = meshopt_mesh_to_buffer(_p, 0), _far = 0, _off = 0, _tex = 0, _colors = true;
    for (var _k = 0; _k < 60; _k++)
    {
        var _v = _k * 83, _from = _v * 36, _to = _v * 16, _n = [0, 0, 0];
        for (var _c = 0; _c < 3; _c++) _far = max(_far, abs(buffer_peek(_b, _to + _c * 2, buffer_u16) / 65535 * _i.unpack[3] + _i.unpack[_c] - buffer_peek(_a, _from + _c * 4, buffer_f32)));
        _n[0] = buffer_peek(_b, _to + 6, buffer_u8) / 127 - 1;
        _n[1] = buffer_peek(_b, _to + 7, buffer_u8) / 127 - 1;
        _n[2] = 1 - abs(_n[0]) - abs(_n[1]);
        var _t = max(-_n[2], 0);
        _n[0] += _n[0] >= 0 ? -_t : _t;
        _n[1] += _n[1] >= 0 ? -_t : _t;
        var _l = point_distance_3d(0, 0, 0, _n[0], _n[1], _n[2]);
        for (var _c = 0; _c < 3; _c++) _off = max(_off, abs(_n[_c] / _l - buffer_peek(_a, _from + 12 + _c * 4, buffer_f32)));
        for (var _c = 0; _c < 2; _c++) _tex = max(_tex, abs(buffer_peek(_b, _to + 12 + _c * 2, buffer_u16) / 65535 - buffer_peek(_a, _from + 28 + _c * 4, buffer_f32)));
        if (buffer_peek(_b, _to + 8, buffer_u32) != buffer_peek(_a, _from + 24, buffer_u32)) _colors = false;
    }
    mo_ok(_far < 0.00003, $"positions are at most {_far} off");
    mo_ok(_off < 0.012, $"normals are at most {_off} off");
    mo_ok(_tex < 0.00005 && _colors, $"texture coordinates are at most {_tex} off, colours: {_colors}");
    buffer_delete(_a);
    buffer_delete(_b);
    mo_hash("packed list", meshopt_mesh_to_buffer(_p));
    mo_hash("packed strip 1", meshopt_mesh_to_buffer(_p, 1, MeshoptOutput.Strip));
    mo_same(meshopt_mesh_optimize(_p), 0, "a packed mesh can be put in order");
    mo_error(meshopt_mesh_pack(_p), MeshoptError.NotPossible, "pack twice");
    mo_error(meshopt_mesh_simplify(_p, 100), MeshoptError.NotPossible, "simplify packed");
    mo_error(meshopt_mesh_quantize(_p), MeshoptError.NotPossible, "round packed");
    meshopt_mesh_destroy(_p);
    // rounding
    var _q = meshopt_mesh_copy(_m), _plain = meshopt_mesh_save(_m);
    mo_same(meshopt_mesh_quantize(_q), 0, "round");
    var _small = meshopt_mesh_save(_q);
    mo_ok(buffer_get_size(_small) < buffer_get_size(_plain) * 0.75, $"{buffer_get_size(_plain)} to {buffer_get_size(_small)} bytes");
    mo_same(meshopt_mesh_get_info(_q).stride, 36, "the same format");
    for (var _k = 0; _k < 6; _k++) mo_near(meshopt_mesh_get_info(_q).bounds[_k], _o.bounds[_k], $"bound {_k}", 0.0003);
    buffer_delete(_plain);
    buffer_delete(_small);
    mo_hash("rounded list", meshopt_mesh_to_buffer(_q));
    mo_same(meshopt_mesh_quantize(_q, 3, 2, 2, 3), 0, "round roughly");
    mo_ok(meshopt_mesh_get_info(_q).vertices < 1014, $"equal vertices are merged: {meshopt_mesh_get_info(_q).vertices}");
    mo_hash("rough list", meshopt_mesh_to_buffer(_q));
    var _before = mo_print(_m);
    mo_same(meshopt_mesh_quantize(_m, 0, 0, 0, 0), 0, "round nothing");
    mo_same(mo_print(_m), _before, "changes nothing");
    meshopt_mesh_destroy(_q);
    meshopt_mesh_destroy(_m);
}

function mo_files()
{
    var _m = mo_ball();
    meshopt_mesh_build_levels(_m, 3, 0.5);
    meshopt_mesh_optimize(_m);
    var _p = meshopt_mesh_pack(_m);
    global.mo_state.shared = { good: meshopt_mesh_save(_m), packed: meshopt_mesh_save(_p) };
    for (var _k = 0; _k < 2; _k++)
    {
        var _b = _k == 0 ? global.mo_state.shared.good : global.mo_state.shared.packed, _from = _k == 0 ? _m : _p, _l = meshopt_mesh_load(_b);
        mo_ok(_l > 0, $"load {_k}");
        mo_same(json_stringify(meshopt_mesh_get_info(_l)), json_stringify(meshopt_mesh_get_info(_from)), $"info {_k}");
        for (var _i = 0; _i < 4; _i++)
        {
            mo_same(json_stringify(meshopt_mesh_get_level(_l, _i)), json_stringify(meshopt_mesh_get_level(_from, _i)), $"level {_i} of {_k}");
        }
        // a triangle may start at another corner, so the vertices are compared, and what is saved again
        var _x = meshopt_mesh_to_buffer(_l, 0, MeshoptOutput.Vertices), _y = meshopt_mesh_to_buffer(_from, 0, MeshoptOutput.Vertices);
        mo_same(buffer_md5(_x, 0, buffer_get_size(_x)), buffer_md5(_y, 0, buffer_get_size(_y)), $"vertices of {_k}");
        buffer_delete(_x);
        buffer_delete(_y);
        mo_same(mo_print(_l), mo_print(_from), $"saved again {_k}");
        meshopt_mesh_destroy(_l);
    }
    // inside a larger buffer
    var _n = buffer_get_size(global.mo_state.shared.good), _big = buffer_create(_n + 100, buffer_grow, 1);
    buffer_copy(global.mo_state.shared.good, 0, _n, _big, 33);
    var _l = meshopt_mesh_load(_big, 33, _n);
    mo_same(_l > 0 ? mo_print(_l) : _l, mo_print(_m), "from the middle of a buffer");
    if (_l > 0) meshopt_mesh_destroy(_l);
    mo_error(meshopt_mesh_load(_big, 34, _n), MeshoptError.InvalidData, "one byte off");
    mo_error(meshopt_mesh_load(_big, 33, _n + 5000), MeshoptError.BufferTooSmall, "beyond the end");
    mo_error(meshopt_mesh_load(_big, 0, 0), MeshoptError.InvalidData, "no bytes");
    buffer_delete(_big);
    // files
    mo_same(meshopt_mesh_save_file(_m, "gmmeshopt_test.gmo"), _n, "save a file");
    _l = meshopt_mesh_load_file("gmmeshopt_test.gmo");
    mo_same(_l > 0 ? mo_print(_l) : _l, mo_print(_m), "load it");
    if (_l > 0) meshopt_mesh_destroy(_l);
    file_delete("gmmeshopt_test.gmo");
    mo_same(meshopt_mesh_load_file("gmmeshopt_test.gmo"), MeshoptError.InvalidData, "a file that is not there");
    meshopt_mesh_destroy(_m);
    meshopt_mesh_destroy(_p);
    // damage
    repeat (6) mo_then(function()
    {
        var _refused = 0, _left = meshopt_get_mesh_count();
        for (var _i = 0; _i < 40; _i++)
        {
            var _from = _i mod 2 == 0 ? global.mo_state.shared.good : global.mo_state.shared.packed, _size = buffer_get_size(_from), _b = buffer_create(_size, buffer_fixed, 1);
            buffer_copy(_from, 0, _size, _b, 0);
            var _cut = _size;
            if (_i mod 4 == 3) _cut = mo_random(_size);
            else
            {
                var _at = mo_random(_size);
                buffer_poke(_b, _at, buffer_u8, buffer_peek(_b, _at, buffer_u8) ^ (1 + mo_random(255)));
            }
            var _r = meshopt_mesh_load(_b, 0, _cut);
            if (_r < 0 && meshopt_last_error() != "") _refused++;
            if (_r > 0) meshopt_mesh_destroy(_r);
            buffer_delete(_b);
        }
        mo_same(_refused, 40, "damaged files that are refused");
        mo_same(meshopt_get_mesh_count(), _left, "and leave nothing behind");
    });
    mo_then(function()
    {
        mo_hash("file", global.mo_state.shared.good);
        mo_hash("packed file", global.mo_state.shared.packed);
    });
}

function mo_raw()
{
    var _m = mo_ball();
    meshopt_mesh_optimize(_m);
    var _v = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Vertices), _16 = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Indices16), _32 = meshopt_mesh_to_buffer(_m, 0, MeshoptOutput.Indices32);
    var _sources = [_v, _16, _32, _16, _32], _codecs = [0, 1, 1, 2, 2], _counts = [1014, 5184, 5184, 5184, 5184], _sizes = [36, 2, 4, 2, 4];
    for (var _i = 0; _i < 5; _i++)
    {
        var _e = meshopt_encode(_sources[_i], 0, _codecs[_i], _counts[_i], _sizes[_i]), _all = _counts[_i] * _sizes[_i];
        if (!mo_ok(!is_numeric(_e) || _e >= 0, $"encode {_i}")) continue;
        mo_ok(buffer_get_size(_e) < _all, $"{_i}: {_all} to {buffer_get_size(_e)} bytes");
        var _d = meshopt_decode(_e, 0, -1, _codecs[_i], _counts[_i], _sizes[_i]);
        if (mo_ok(!is_numeric(_d) || _d >= 0, $"decode {_i}"))
        {
            if (_codecs[_i] != MeshoptCodec.Triangles) mo_same(buffer_md5(_d, 0, _all), buffer_md5(_sources[_i], 0, _all), $"the same bytes {_i}");
            else mo_same(buffer_get_size(_d), _all, $"as many {_i}");
            buffer_delete(_d);
        }
        mo_error(meshopt_decode(_e, 0, buffer_get_size(_e) div 2, _codecs[_i], _counts[_i], _sizes[_i]), MeshoptError.DamagedData, $"half of it {_i}");
        mo_hash($"raw {_i}", _e);
    }
    // a filter, as glTF files use it: 8-bit octahedral normals
    var _o = buffer_create(16, buffer_fixed, 1);
    buffer_write(_o, buffer_s8, 0); buffer_write(_o, buffer_s8, 0); buffer_write(_o, buffer_s8, 127); buffer_write(_o, buffer_s8, 5);
    buffer_write(_o, buffer_s8, 127); buffer_write(_o, buffer_s8, 0); buffer_write(_o, buffer_s8, 127); buffer_write(_o, buffer_s8, 6);
    buffer_write(_o, buffer_s8, 0); buffer_write(_o, buffer_s8, -127); buffer_write(_o, buffer_s8, 127); buffer_write(_o, buffer_s8, 7);
    buffer_write(_o, buffer_s8, 127); buffer_write(_o, buffer_s8, 127); buffer_write(_o, buffer_s8, 127); buffer_write(_o, buffer_s8, 8);
    var _e = meshopt_encode(_o, 0, MeshoptCodec.Vertices, 4, 4), _d = meshopt_decode(_e, 0, -1, MeshoptCodec.Vertices, 4, 4, MeshoptFilter.Octahedral), _text = "";
    for (var _i = 0; _i < 16; _i++) _text += $"{buffer_peek(_d, _i, buffer_s8)} ";
    mo_same(_text, "0 0 127 5 127 0 0 6 0 -127 0 7 0 0 -127 8 ", "octahedral filter");
    mo_error(meshopt_decode(_e, 0, -1, MeshoptCodec.Vertices, 4, 4, 9), MeshoptError.InvalidArgument, "no such filter");
    buffer_delete(_d);
    buffer_delete(_e);
    mo_error(meshopt_encode(_o, 0, 7, 4, 4), MeshoptError.InvalidArgument, "no such codec");
    mo_error(meshopt_encode(_o, 0, MeshoptCodec.Vertices, 4, 3), MeshoptError.InvalidArgument, "3 bytes");
    mo_error(meshopt_encode(_o, 0, MeshoptCodec.Vertices, 5, 4), MeshoptError.BufferTooSmall, "too many vertices");
    mo_error(meshopt_encode(_o, 0, MeshoptCodec.Triangles, 4, 4), MeshoptError.InvalidArgument, "4 is no multiple of 3");
    buffer_delete(_o);
    buffer_delete(_v);
    buffer_delete(_16);
    buffer_delete(_32);
    meshopt_mesh_destroy(_m);
}

function mo_model()
{
    var _m = demo_helmet();
    if (!mo_ok(_m > 0, "load the helmet")) return;
    global.mo_state.shared = { mesh: _m };
    var _i = meshopt_mesh_get_info(_m);
    mo_same($"{_i.vertices} {_i.triangles} {_i.stride} {_i.levels}", "14085 23358 32 1", "the helmet");
    mo_then(function()
    {
        var _t = current_time, _made = meshopt_mesh_build_levels(global.mo_state.shared.mesh, 6, 0.5);
        mo_ok(_made >= 4, $"{_made} levels");
        mo_log($"  {_made} levels of 23,358 triangles in {current_time - _t} ms");
    });
    mo_then(function()
    {
        var _m = global.mo_state.shared.mesh, _t = current_time, _text = "";
        meshopt_mesh_optimize(_m);
        mo_log($"  put in order in {current_time - _t} ms");
        for (var _i = 0; _i < meshopt_mesh_level_count(_m); _i++)
        {
            _text += $" {meshopt_mesh_get_level(_m, _i).triangles}";
            mo_hash($"helmet {_i}", meshopt_mesh_to_buffer(_m, _i, MeshoptOutput.Strip));
        }
        mo_log($"  triangles:{_text}");
    });
    mo_then(function()
    {
        var _m = global.mo_state.shared.mesh;
        mo_hash("helmet file", meshopt_mesh_save(_m));
        meshopt_mesh_quantize(_m);
        mo_hash("helmet rounded file", meshopt_mesh_save(_m));
        var _p = meshopt_mesh_pack(_m);
        mo_hash("helmet packed file", meshopt_mesh_save(_p));
        meshopt_mesh_destroy(_p);
        meshopt_mesh_destroy(_m);
    });
}

function mo_wrong()
{
    var _f = demo_format(), _b = buffer_create(36 * 6, buffer_fixed, 4), _bad = MeshoptError.InvalidArgument, _none = MeshoptError.InvalidHandle;
    buffer_fill(_b, 0, buffer_u8, 0, 216);
    mo_error(meshopt_mesh_create(_b, []), _bad, "an empty layout");
    mo_error(meshopt_mesh_create(_b, [36]), _bad, "no attributes");
    mo_error(meshopt_mesh_create(_b, [36, 1, 3, 0]), _bad, "no position");
    mo_error(meshopt_mesh_create(_b, [36, 0, 4, 0]), _bad, "a position of 4 floats");
    mo_error(meshopt_mesh_create(_b, [36, 0, 3, 28]), _bad, "an attribute beyond the vertex");
    mo_error(meshopt_mesh_create(_b, [36, 0, 3, -4]), _bad, "an attribute before the vertex");
    mo_error(meshopt_mesh_create(_b, [36, 0, 3]), _bad, "half an attribute");
    mo_error(meshopt_mesh_create(_b, [35, 0, 3, 0]), _bad, "35 bytes");
    mo_error(meshopt_mesh_create(_b, [infinity, 0, 3, 0]), _bad, "infinite bytes");
    mo_error(meshopt_mesh_create(_b, [36, NaN, NaN, NaN]), _bad, "not a number");
    mo_error(meshopt_mesh_create(_b, _f, -36), _bad, "a negative offset");
    mo_error(meshopt_mesh_create(_b, _f, 0, 9), MeshoptError.BufferTooSmall, "too many vertices");
    mo_error(meshopt_mesh_create(_b, _f, 0, 4), MeshoptError.InvalidData, "4 vertices");
    mo_ok(meshopt_mesh_create(_b, _f, 0, 0) < 0, "no vertices");
    mo_ok(meshopt_mesh_create(_b, _f) < 0, "only triangles without a surface");
    for (var _i = 0; _i < 54; _i++) buffer_poke(_b, _i * 4, buffer_f32, _i mod 7);
    var _m = meshopt_mesh_create(_b, _f);
    mo_ok(_m > 0, "two triangles");
    buffer_poke(_b, 36, buffer_f32, NaN);
    mo_error(meshopt_mesh_create(_b, _f), MeshoptError.InvalidData, "a position that is not a number");
    buffer_poke(_b, 36, buffer_f32, infinity);
    mo_error(meshopt_mesh_create(_b, _f), MeshoptError.InvalidData, "an infinite position");
    buffer_poke(_b, 36, buffer_f32, 1);
    var _t = buffer_create(12, buffer_fixed, 2);
    for (var _i = 0; _i < 6; _i++) buffer_write(_t, buffer_u16, _i);
    var _n = meshopt_mesh_create_indexed(_b, 0, 6, _f, _t, 0, 6, MeshoptIndex.U16);
    mo_ok(_n > 0, "with indices");
    meshopt_mesh_destroy(_n);
    mo_error(meshopt_mesh_create_indexed(_b, 0, 5, _f, _t, 0, 6, MeshoptIndex.U16), MeshoptError.InvalidData, "an index too high");
    mo_error(meshopt_mesh_create_indexed(_b, 0, 6, _f, _t, 0, 6, 3), _bad, "indices of 3 bytes");
    mo_error(meshopt_mesh_create_indexed(_b, 0, 6, _f, _t, 0, 6, MeshoptIndex.U32), MeshoptError.BufferTooSmall, "too few bytes");
    mo_error(meshopt_mesh_create_indexed(_b, 0, 6, _f, _t, 0, 5, MeshoptIndex.U16), MeshoptError.InvalidData, "5 indices");
    buffer_delete(_t);
    // numbers that make no sense
    mo_error(meshopt_mesh_build_levels(_m, 0, 0.5), _bad, "no levels");
    mo_error(meshopt_mesh_build_levels(_m, 4, 1), _bad, "a ratio of 1");
    mo_error(meshopt_mesh_build_levels(_m, 4, NaN), _bad, "a ratio that is not a number");
    mo_error(meshopt_mesh_simplify(_m, -1), _bad, "less than no triangles");
    mo_error(meshopt_mesh_simplify(_m, 1, { from_level: 4 }), _bad, "from a level that is not there");
    mo_error(meshopt_mesh_simplify(_m, 1, { flags: 1000 }), _bad, "unknown flags");
    mo_error(meshopt_mesh_simplify(_m, 1, { normal: -1 }), _bad, "a negative weight");
    mo_error(meshopt_mesh_optimize(_m, 99), _bad, "unknown order");
    mo_error(meshopt_mesh_optimize(_m, 7, 0.5), _bad, "a threshold below 1");
    mo_error(meshopt_mesh_quantize(_m, 40), _bad, "40 bits");
    mo_error(meshopt_mesh_to_buffer(_m, 1), _bad, "a level that is not there");
    mo_error(meshopt_mesh_to_buffer(_m, -1), _bad, "level -1");
    mo_error(meshopt_mesh_to_buffer(_m, 0, 6), _bad, "an unknown output");
    mo_error(meshopt_mesh_to_vertex_buffer(_m, 0, MeshoptOutput.Vertices), _bad, "no triangles for a vertex buffer");
    mo_nothing(meshopt_mesh_get_level(_m, 1), _bad, "facts of a level that is not there");
    mo_nothing(meshopt_mesh_get_stats(_m, 1), _bad, "statistics of it");
    meshopt_mesh_destroy(_m);
    // a mesh that is gone
    var _gone = [_m, -1, NaN, 0.5];
    for (var _k = 0; _k < 4; _k++)
    {
        var _x = _gone[_k];
        mo_error(meshopt_mesh_copy(_x), _none, "copy nothing");
        mo_nothing(meshopt_mesh_get_info(_x), _none, "info of nothing");
        mo_nothing(meshopt_mesh_get_stats(_x, 0), _none, "statistics of nothing");
        mo_error(meshopt_mesh_level_count(_x), _none, "levels of nothing");
        mo_error(meshopt_mesh_optimize(_x), _none, "order of nothing");
        mo_error(meshopt_mesh_build_levels(_x), _none, "levels for nothing");
        mo_error(meshopt_mesh_simplify(_x, 5), _none, "simplify nothing");
        mo_error(meshopt_mesh_quantize(_x), _none, "round nothing");
        mo_error(meshopt_mesh_pack(_x), _none, "pack nothing");
        mo_error(meshopt_mesh_save(_x), _none, "save nothing");
        mo_error(meshopt_mesh_to_buffer(_x), _none, "output of nothing");
        mo_error(meshopt_mesh_build_levels_async(_x, 4, 0.5, {}, function() { mo_ok(false, "this callback must not come"); }), _none, "background for nothing");
    }
    var _model = new MeshoptModel(_m);
    mo_ok(is_string(_model.error) && _model.vertex_buffer == -1, "no model of nothing");
    _model.submit(-1);
    _model.destroy();
    mo_nothing(meshopt_mesh_get_format(_m), _none, "no format of nothing");
    buffer_delete(_b);
}

function mo_background()
{
    var _a = mo_ball(), _b = mo_ball();
    global.mo_state.shared = { a: _a, b: _b, c: mo_ball(), text: "", calls: 0 };
    meshopt_mesh_build_levels(_b, 4, 0.5);
    var _r = meshopt_mesh_build_levels_async(_a, 4, 0.5, {}, function(_mesh, _made, _message)
    {
        global.mo_state.shared.calls++;
        global.mo_state.shared.text += $"a {_mesh == global.mo_state.shared.a} {_made} {_message};";
    });
    mo_same(_r, 0, "started");
    if (meshopt_mesh_get_info(_a).busy)
    {
        mo_error(meshopt_mesh_optimize(_a), MeshoptError.Busy, "no change while it is busy");
        mo_error(meshopt_mesh_build_levels_async(_a, 4, 0.5, {}, function() { mo_ok(false, "this callback must not come"); }), MeshoptError.Busy, "nor a second start");
        mo_same(meshopt_mesh_get_info(_a).vertices, 1014, "but it can be read");
    }
    else repeat (3) mo_ok(true, "it was done at once");
    // the second is destroyed while it waits
    mo_same(meshopt_mesh_build_levels_async(global.mo_state.shared.c, 4, 0.5, {}, function(_mesh, _made, _message)
    {
        global.mo_state.shared.calls++;
        mo_ok(_made == MeshoptError.InvalidHandle && _message != "", $"destroyed: {_made} {_message}");
    }), 0, "another one");
    mo_same(meshopt_mesh_destroy(global.mo_state.shared.c), 0, "destroy it at once");
    mo_until(function() { return global.mo_state.shared.calls >= 2; });
    mo_then(function()
    {
        var _s = global.mo_state.shared;
        mo_same(_s.text, $"a {true} 4 ;", "the callback");
        mo_ok(!meshopt_mesh_get_info(_s.a).busy, "not busy any more");
        mo_same(mo_print(_s.a), mo_print(_s.b), "the same levels as at once");
        meshopt_mesh_destroy(_s.a);
        meshopt_mesh_destroy(_s.b);
    });
}

function mo_picking()
{
    mo_near(meshopt_focal(720, 90), 360, "focal length at 90 degrees");
    mo_near(meshopt_focal(720, -90), 360, "GameMaker's negative angle");
    var _e = [0, 0.01, 0.02, 0.1], _f = 100;
    mo_same($"{meshopt_pick_level(_e, 0, _f)} {meshopt_pick_level(_e, 0.9, _f)} {meshopt_pick_level(_e, 1.1, _f)} {meshopt_pick_level(_e, 5, _f)} {meshopt_pick_level(_e, 11, _f)}", "0 0 1 2 3", "by distance");
    mo_same(meshopt_pick_level(_e, 1.1, _f, 2), 2, "2 pixels");
    mo_same($"{meshopt_pick_level(_e, 0.9, _f, 1, 1)} {meshopt_pick_level(_e, 0.8, _f, 1, 1)} {meshopt_pick_level(_e, 0.9, _f, 1, 0)}", "1 0 0", "a level is left later than it is taken");
    mo_same(meshopt_pick_level([0], 100, _f), 0, "only one level");
    mo_same(meshopt_pick_level(_e, -5, _f), 0, "inside the model");
}

/// Draws on a surface and returns its bytes
function mo_picture(_draw)
{
    var _s = surface_create(256, 256), _b = buffer_create(262144, buffer_fixed, 1);
    surface_set_target(_s);
    draw_clear(c_black);
    demo_view_begin(2, 2.4, 1.6, 0, 0, 0, 256, 256);
    _draw();
    demo_view_end();
    surface_reset_target();
    buffer_get_surface(_b, _s, 0);
    surface_free(_s);
    return _b;
}
/// [pixels that are drawn, pixels that differ clearly, average difference]
function mo_compare(_a, _b, _limit)
{
    var _drawn = 0, _other = 0, _sum = 0;
    for (var _i = 0; _i < 262144; _i += 4 * 5)
    {
        var _x = buffer_peek(_a, _i + 1, buffer_u8), _y = buffer_peek(_b, _i + 1, buffer_u8), _d = abs(_x - _y);
        if (_x > 0) _drawn++;
        if (_d > _limit) _other++;
        _sum += _d;
    }
    return [_drawn, _other, _sum / max(1, _drawn)];
}
function mo_drawing()
{
    var _m = mo_ball();
    meshopt_mesh_build_levels(_m, 3, 0.5);
    meshopt_mesh_optimize(_m);
    var _p = meshopt_mesh_pack(_m), _s = { list: new MeshoptModel(_m, demo_format(), MeshoptOutput.List), strip: new MeshoptModel(_m, demo_format()), own: new MeshoptModel(_m), packed: new MeshoptModel(_p) };
    global.mo_state.shared = _s;
    _s.lines = meshopt_mesh_to_vertex_buffer(_m, 1, MeshoptOutput.Lines);
    _s.single = meshopt_mesh_to_vertex_buffer(_m, 1);
    meshopt_mesh_destroy(_m);
    meshopt_mesh_destroy(_p);
    mo_ok(_s.list.error == undefined && _s.strip.error == undefined && _s.packed.error == undefined, "models");
    mo_ok(_s.list.primitive == pr_trianglelist && _s.strip.primitive == pr_trianglestrip, "a smooth model becomes a strip");
    mo_ok(_s.packed.bytes < _s.list.bytes * 0.3, $"{_s.list.bytes} bytes as a list, {_s.strip.bytes} as a strip, {_s.packed.bytes} packed");
    mo_same(array_length(_s.strip.levels), 4, "levels of the model");
    mo_near(_s.strip.radius, 1.9, "radius", 0.3);
    mo_near(_s.strip.x, 0, "middle", 0.05);
    mo_same($"{_s.strip.pick(1, 400)} {_s.strip.pick(100000, 400)}", "0 3", "pick");
    for (var _i = 0; _i < 4; _i++) mo_then(method({ level: _i }, function()
    {
        global.mo_level = level;
        var _list = mo_picture(function() { demo_shader(c_white); global.mo_state.shared.list.submit(-1, global.mo_level); });
        var _strip = mo_picture(function() { demo_shader(c_white); global.mo_state.shared.strip.submit(-1, global.mo_level); });
        var _own = mo_picture(function() { demo_shader(c_white); global.mo_state.shared.own.submit(-1, global.mo_level); });
        var _packed = mo_picture(function() { demo_shader(c_white, 1, global.mo_state.shared.packed.unpack); global.mo_state.shared.packed.submit(-1, global.mo_level); });
        var _c = mo_compare(_list, _strip, 4);
        mo_ok(_c[0] > 1500 && _c[1] <= 3, $"level {level}: a strip looks like a list: {_c}");
        _c = mo_compare(_list, _own, 4);
        mo_ok(_c[0] > 1500 && _c[1] <= 3, $"level {level}: with a format of its own: {_c}");
        _c = mo_compare(_list, _packed, 24);
        mo_ok(_c[0] > 1500 && _c[1] <= 20 && _c[2] < 3, $"level {level}: packed: {_c}");
        if (level == 1)
        {
            var _single = mo_picture(function() { demo_shader(c_white); vertex_submit(global.mo_state.shared.single, pr_trianglestrip, -1); });
            _c = mo_compare(_list, _single, 4);
            mo_ok(_c[1] <= 3, $"one level in its own vertex buffer: {_c}");
            var _lines = mo_picture(function() { demo_shader(c_white, 0); vertex_submit(global.mo_state.shared.lines, pr_linelist, -1); });
            _c = mo_compare(_lines, _list, 4);
            mo_ok(_c[0] > 300 && _c[0] < 12000, $"lines: {_c}");
            buffer_delete(_single);
            buffer_delete(_lines);
        }
        buffer_delete(_list);
        buffer_delete(_strip);
        buffer_delete(_own);
        buffer_delete(_packed);
    }));
    mo_then(function()
    {
        var _s = global.mo_state.shared;
        _s.list.destroy();
        _s.strip.destroy();
        _s.own.destroy();
        _s.packed.destroy();
        _s.packed.destroy();
        vertex_delete_buffer(_s.lines);
        vertex_delete_buffer(_s.single);
    });
}

function mo_left()
{
    global.mo_state.shared = {};
    mo_same(meshopt_get_mesh_count(), 0, "every mesh was destroyed");
}

/// The size and the MD5 of what the test makes, on every platform
function mo_known()
{
    static _known = {
        "ball list": "186624 1d5a12d99e4833ddc03f6b7271b58bb9",
        "ball cache list": "186624 0dc8870e8bc27db55345204628d74e15",
        "ball all list": "186624 0be9d146d431906d3f474653e520c2cd",
        "ball strip": "78552 bfd4dd2d9ae42ac78e3de13004f82d38",
        "ball lines": "186624 c5229950acc0b8464472e7a4d9b28e53",
        "ball vertices": "36504 785029e5f521149322d19b711db7c109",
        "ball indices 16": "10368 bfbcbaa25a2f463bfb786e0cddffae64",
        "ball indices 32": "20736 449124f050594f1ce9246516683d4e32",
        "level 1": "93312 dcafbd2eb838fb496c3f2515f44a451c",
        "level 2": "46656 0aa023b00c4b4b24a87880b6736dbb25",
        "level 3": "23328 b93254646d608a8538b8159ec3af3121",
        "level 4": "11664 9a86d9dd21997dc039e10f7c6244c458",
        "level 5": "5832 0519aa2cd29a12ca992f52e78297179e",
        "level 3 strip": "13212 5067718e0f3d64ee3ca089bf73d8bb9d",
        "single 1": "64800 28882bbb639973d1eb480c2e4fabd372",
        "single 2": "109296 36c31605ad4480ef45c4a2671bf0e7fb",
        "single 3": "32400 e69a1fea2df0a4ece74e93e06e3186aa",
        "single 4": "5616 78543e4346d2754bac05f2fd4f4ae7d4",
        "single 5": "64800 6f70d3911323031409f08c842be793d4",
        "packed list": "82944 50a462595372f984f122424ad2a9fee5",
        "packed strip 1": "22128 955374450e50f4572df7d915052a4f63",
        "rounded list": "186624 4f535c60a341b9dcddade6915c8b366a",
        "rough list": "55728 7a054ce93e8723fff8a92309667c1466",
        "file": "32791 9e203e54d5cce1c37b4ad4578c32fd39",
        "packed file": "18642 be507a42c293bdb4953e7f1136292778",
        "raw 0": "26869 7cbc2185bd6647f14c2db6d3dee5d3ed",
        "raw 1": "1994 5091058422be6e36d2c39702592f4007",
        "raw 2": "1994 5091058422be6e36d2c39702592f4007",
        "raw 3": "5255 d219cf1e2a2f930a862975ea41a53eb6",
        "raw 4": "5255 d219cf1e2a2f930a862975ea41a53eb6",
        "helmet 0": "1201056 7041b434f95d304dd79f8b19864fde76",
        "helmet 1": "632960 263a022f0aa645329f609d64f9bfc511",
        "helmet 2": "328672 620bced863d51dbb4ed43d79d1246a44",
        "helmet 3": "173632 e76387a5c3a4e707361d26b5df93f045",
        "helmet 4": "91776 a2af949d3c27ef206b34ef89ac508d54",
        "helmet 5": "47328 2718da5d31c22eababe5af31bddb2a76",
        "helmet file": "469627 fd0c42f9d847012b3dc65fe49b52d4ba",
        "helmet rounded file": "291800 300b6f92603116c7d18143a42799b823",
        "helmet packed file": "255036 0062e6df514c16a6c7c43b666764d808",
        "flat last": "23328 c508bdf146d9ea1d00e484802b24cd20",
        "helmet 6": "23904 ff814f762a0eb4736197e82a8b228a8e",
    };
    return _known;
}
