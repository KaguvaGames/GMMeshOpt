// The demo's pages. Each has title, step(seconds), scene() for the 3D part, draw() and clean()

/// All detail levels of a model beside each other, solid and as lines
function DemoLevelsPage(_still) constructor
{
    title = "Detail levels, side by side";
    still = _still;
    turn = 28;
    lean = 12;
    held = false;
    mouse_was = [0, 0];
    helmet = true;
    model = undefined;
    lines = [];
    done = false;
    took = 0;
    began = 0;
    mesh = -1;
    alive = true;

    static open = function()
    {
        close();
        done = false;
        mesh = helmet ? demo_helmet() : demo_ball(48);
        began = get_timer();
        var _page = self;
        // in the background: the game goes on
        meshopt_mesh_build_levels_async(mesh, 5, 0.5, {}, method({ page: _page }, function(_mesh, _made, _message)
        {
            if (page.alive && page.mesh == _mesh && _made >= 0) page.ready();
        }));
    };
    static ready = function()
    {
        took = get_timer() - began;
        meshopt_mesh_optimize(mesh);
        model = new MeshoptModel(mesh);
        for (var _i = 0; _i < array_length(model.levels); _i++) array_push(lines, meshopt_mesh_to_vertex_buffer(mesh, _i, MeshoptOutput.Lines));
        meshopt_mesh_destroy(mesh);
        mesh = -1;
        done = true;
    };
    static close = function()
    {
        if (mesh != -1) meshopt_mesh_destroy(mesh);
        mesh = -1;
        if (model != undefined) model.destroy();
        model = undefined;
        for (var _i = 0; _i < array_length(lines); _i++) vertex_delete_buffer(lines[_i]);
        lines = [];
    };
    static step = function(_seconds)
    {
        if (!still && !held) turn += _seconds * 20;
        if (mouse_check_button_pressed(mb_left) && demo_mouse_in(0, 80, DEMO_W, 540)) held = true;
        if (!mouse_check_button(mb_left)) held = false;
        var _x = device_mouse_x_to_gui(0), _y = device_mouse_y_to_gui(0);
        if (held)
        {
            turn += (_x - mouse_was[0]) * 0.5;
            lean = clamp(lean + (_y - mouse_was[1]) * 0.4, -80, 80);
        }
        mouse_was = [_x, _y];
    };
    static columns = function() { return min(6, array_length(model.levels)); };
    /// The level in a column: all of them, or an even spread
    static column = function(_i)
    {
        var _n = array_length(model.levels);
        return _n <= 6 ? _i : round(_i * (_n - 1) / 5);
    };
    static column_x = function(_i) { return DEMO_W / 2 + (_i - (columns() - 1) / 2) * 209; };
    static scene = function()
    {
        if (!done) return;
        var _unit = 74; // pixels
        demo_view_begin(0, 20, 0, 0, 0, 0, DEMO_W, DEMO_H, DEMO_H / _unit);
        for (var _i = 0; _i < columns(); _i++)
        {
            var _l = column(_i), _x = (column_x(_i) - DEMO_W / 2) / _unit;
            for (var _row = 0; _row < 2; _row++)
            {
                var _at = matrix_multiply(matrix_build(0, 0, 0, 0, 0, turn, 1, 1, 1), matrix_build(_x, 0, (_row == 0 ? 150 : -106) / _unit, lean, 0, 0, 1, 1, 1));
                matrix_set(matrix_world, _at);
                demo_shader(_row == 0 ? #c9d3e4 : #161c28);
                model.submit(-1, _l);
                if (_row == 0) continue;
                // the lines, a little nearer to the camera
                matrix_set(matrix_world, matrix_multiply(_at, matrix_build(0, 0.02, 0, 0, 0, 0, 1, 1, 1)));
                demo_shader(demo_level_color(_i), 0);
                vertex_submit(lines[_l], pr_linelist, -1);
            }
        }
        demo_view_end();
    };
    static draw = function()
    {
        if (!done) demo_text(DEMO_W / 2, 320, "Building the levels in the background...", DEMO_SOFT, 30, fa_center);
        else for (var _i = 0; _i < columns(); _i++)
        {
            var _n = column(_i), _l = model.levels[_n], _x = column_x(_i);
            demo_round(_x - 100, 602, 200, 104, DEMO_PANEL, 16);
            demo_round(_x - 100, 602, 200, 6, demo_level_color(_i), 6);
            demo_text(_x, 610, _n == 0 ? "Full mesh" : $"Level {_n}", demo_level_color(_i), 24, fa_center);
            demo_text(_x, 638, $"{demo_count(_l.triangles)} triangles", c_white, 25, fa_center);
            demo_text(_x, 674, _n == 0 ? $"{demo_count(_l.count)} vertices" : $"error about {string_format(_l.error / (model.radius * 2) * 100, 1, 2)} %", DEMO_SOFT, 20, fa_center);
        }
        if (demo_button(DEMO_W - 262, 8, 120, 50, "Helmet", helmet) && !helmet) { helmet = true; open(); }
        if (demo_button(DEMO_W - 132, 8, 120, 50, "Ball", !helmet) && helmet) { helmet = false; open(); }
        if (done) demo_text(DEMO_W / 2, 52, $"{array_length(model.levels) - 1} levels, made in {round(took / 1000)} ms while the game went on. Drag to turn", DEMO_SOFT, 20, fa_center);
    };
    static clean = function()
    {
        alive = false;
        close();
    };
    open();
}

/// Hundreds of models, each with the level that its distance allows
function DemoFieldPage(_still) constructor
{
    title = "A level for every distance";
    still = _still;
    time = 0;
    on = true;
    colors = true;
    pixels = 1;
    side = 24;
    drawn = 0;
    whole = 0;
    vertices = 0;
    counts = [];
    now = array_create(side * side, -1);
    var _mesh = demo_helmet();
    meshopt_mesh_build_levels(_mesh, 5, 0.5);
    meshopt_mesh_optimize(_mesh);
    model = new MeshoptModel(_mesh);
    meshopt_mesh_destroy(_mesh);

    static step = function(_seconds) { if (!still) time += _seconds; };
    static scene = function()
    {
        var _focal = meshopt_focal(DEMO_H, 50), _x = 6 * dsin(time * 9), _y = -4 + 3 * dcos(time * 7), _z = 4.2;
        demo_view_begin(_x, _y, _z, _x * 0.3, _y + 14, 0.4, DEMO_W, DEMO_H);
        counts = array_create(array_length(model.levels), 0);
        drawn = 0;
        whole = 0;
        vertices = 0;
        var _last = -1;
        demo_shader(#c9d3e4);
        for (var _i = 0; _i < side * side; _i++)
        {
            var _px = (_i mod side - side / 2 + 0.5) * 3.4, _py = (_i div side) * 3.6;
            var _level = on ? model.pick(point_distance_3d(_x, _y, _z, _px, _py, 0), _focal, pixels, now[_i]) : 0;
            now[_i] = _level;
            counts[_level]++;
            drawn += model.levels[_level].triangles;
            vertices += model.levels[_level].count;
            whole += model.levels[0].triangles;
            if (_level != _last)
            {
                demo_shader(colors ? demo_level_color(_level) : #c9d3e4);
                _last = _level;
            }
            matrix_set(matrix_world, matrix_build(_px, _py, 0, 0, 0, 180 + dsin(_i * 77) * 40, 1, 1, 1));
            model.submit(-1, _level);
        }
        demo_view_end();
    };
    static draw = function()
    {
        demo_round(12, 566, 1256, 142, DEMO_PANEL, 18);
        demo_text(32, 574, $"{demo_count(drawn)} triangles", c_white, 34);
        demo_text(32, 618, $"in {side * side} helmets. All in full detail: {demo_count(whole)}", DEMO_SOFT, 22);
        demo_text(32, 646, $"{demo_count(vertices)} vertices, {fps} frames per second", DEMO_SOFT, 22);
        var _at = 32;
        for (var _i = 0; _i < array_length(counts); _i++) if (counts[_i] > 0)
        {
            var _w = max(44, 520 * counts[_i] / (side * side));
            demo_round(_at, 678, _w - 4, 22, demo_level_color(_i), 6);
            demo_text(_at + _w / 2 - 2, 676, counts[_i], #12161f, 20, fa_center);
            _at += _w;
        }
        if (demo_button(690, 584, 180, 48, on ? "Levels: on" : "Levels: off", on)) on = !on;
        if (demo_button(690, 646, 180, 48, colors ? "Colours: on" : "Colours: off", colors)) colors = !colors;
        pixels = demo_slider("pixels", 910, 600, 320, "Error allowed, in pixels", pixels, 0.25, 8);
    };
    static clean = function() { model.destroy(); };
}

/// What each step does to the bytes
function DemoSizePage() constructor
{
    title = "What each step saves";
    rows = [];
    static add = function(_name, _bytes, _group) { array_push(rows, { name: _name, bytes: _bytes, group: _group }); };
    static packed = function(_buffer) // with GameMaker's own compression on top
    {
        var _c = buffer_compress(_buffer, 0, buffer_get_size(_buffer)), _n = buffer_get_size(_c);
        buffer_delete(_c);
        return _n;
    };
    var _m = demo_helmet(), _b = meshopt_mesh_to_buffer(_m), _was = meshopt_mesh_get_stats(_m, 0);
    var _list = buffer_get_size(_b), _list_zip = packed(_b);
    buffer_delete(_b);
    meshopt_mesh_optimize(_m);
    var _s = meshopt_mesh_get_stats(_m, 0), _p = meshopt_mesh_pack(_m), _ps = meshopt_mesh_get_stats(_p, 0);
    add("Triangles as they are", _list, 0);
    add("As a strip", _s.strip_bytes, 0);
    add("Packed vertices", _ps.list_bytes, 0);
    add("Packed, as a strip", _ps.strip_bytes, 0);
    add("buffer_save", _list, 1);
    add("buffer_compress", _list_zip, 1);
    _b = meshopt_mesh_save(_m);
    add("meshopt_mesh_save", buffer_get_size(_b), 1);
    buffer_delete(_b);
    meshopt_mesh_quantize(_m);
    _b = meshopt_mesh_save(_m);
    add("Rounded and saved", buffer_get_size(_b), 1);
    add("  and buffer_compress", packed(_b), 1);
    buffer_delete(_b);
    _b = meshopt_mesh_save(_p);
    add("Packed and saved", buffer_get_size(_b), 1);
    add("  and buffer_compress", packed(_b), 1);
    buffer_delete(_b);
    meshopt_mesh_destroy(_m);
    meshopt_mesh_destroy(_p);

    static step = function(_seconds) {};
    static scene = function() {};
    static draw = function()
    {
        demo_text(DEMO_W / 2, 54, "The helmet: 23,358 triangles, 14,085 different vertices. Smaller is better", DEMO_SOFT, 20, fa_center);
        var _y = 92, _group = -1;
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i];
            if (_r.group != _group)
            {
                _group = _r.group;
                _y += _group == 0 ? 0 : 14;
                demo_text(40, _y, _group == 0 ? "In the graphics card's memory" : "As a file", DEMO_HOT, 26);
                _y += 38;
            }
            var _w = max(6, 560 * _r.bytes / rows[0].bytes);
            demo_text(40, _y, _r.name, DEMO_TEXT, 24);
            demo_round(330, _y + 5, 560, 26, #171d2a, 8);
            demo_round(330, _y + 5, _w, 26, _r.bytes == rows[0].bytes ? DEMO_SOFT : (_group == 0 ? DEMO_COOL : DEMO_GOOD), 8);
            demo_text(904, _y, demo_bytes(_r.bytes), c_white, 24);
            demo_text(1020, _y + 3, $"{round(100 * _r.bytes / rows[0].bytes)} %", DEMO_SOFT, 20);
            _y += 34;
        }
        demo_text(40, 610, "A strip has fewer vertices because GameMaker has no index buffers: in a list, every triangle brings its own three.", DEMO_SOFT, 20);
        demo_text(40, 638, "Rounded: positions in steps of 1/8192 of the model, normals 1/128, texture coordinates 1/4096.", DEMO_SOFT, 20);
        demo_text(40, 666, "Packed: 12 bytes for a vertex instead of 32. The shader unpacks position, normal and texture coordinate.", DEMO_SOFT, 20);
    };
    static clean = function() {};
}

/// Measures what the graphics card needs. It must finish each picture before the clock stops: one pixel is read back
function DemoSpeedPage(_rounds) constructor
{
    title = "What each step gains in speed";
    rounds = _rounds;
    round_now = 0;
    index = 0;
    done = false;
    copies = 100;
    rows = [];
    models = [];
    static add = function(_name, _model, _level, _kind) { array_push(rows, { name: _name, model: _model, level: _level, kind: _kind, times: [], time: 0 }); };
    static keep = function(_mesh, _output) { var _m = new MeshoptModel(_mesh, undefined, _output); array_push(models, _m); return _m; };
    var _m = demo_helmet();
    var _file = keep(_m, MeshoptOutput.List);
    meshopt_mesh_optimize(_m, MeshoptOptimize.Cache + MeshoptOptimize.Fetch);
    var _cache = keep(_m, MeshoptOutput.List);
    meshopt_mesh_build_levels(_m, 5, 0.5);
    meshopt_mesh_optimize(_m);
    var _list = keep(_m, MeshoptOutput.List), _strip = keep(_m, MeshoptOutput.Strip), _p = meshopt_mesh_pack(_m), _packed_list = keep(_p, MeshoptOutput.List), _packed = keep(_p, MeshoptOutput.Strip);
    meshopt_mesh_destroy(_p);
    meshopt_mesh_destroy(_m);
    add("Nothing (the clock itself)", undefined, 0, 0);
    add("Triangles in the file's order", _file, 0, 0);
    add("Triangles in the best order", _list, 0, 0);
    add("As a strip", _strip, 0, 0);
    add("Packed, as a list", _packed_list, 0, 0);
    add("Packed, as a strip", _packed, 0, 0);
    for (var _i = 1; _i < min(5, array_length(_strip.levels)); _i++) add($"Level {_i}, as a strip", _strip, _i, 0);
    add("Large: file's order", _file, 0, 1);
    add("Large: cache order", _cache, 0, 1);
    add("Large: overdraw order too", _list, 0, 1);
    add("Field: all in full detail", _strip, 0, 2);
    add("Field: a level for each distance", _strip, 1, 2);
    field = new DemoFieldPage(true);
    field.colors = false;
    surface = -1;

    static measure = function(_r)
    {
        if (!surface_exists(surface)) surface = surface_create(DEMO_W, DEMO_H);
        surface_getpixel(surface, 1, 1);
        var _t = get_timer();
        surface_set_target(surface);
        if (_r.kind == 2)
        {
            draw_clear(c_black);
            field.on = _r.level == 1;
            field.scene();
        }
        else if (_r.kind == 1)
        {
            for (var _i = 0; _i < 6; _i++) // from 6 sides, and the depth is cleared for each
            {
                draw_clear(c_black);
                demo_view_begin(2.6 * dcos(_i * 60 + 20), 2.6 * dsin(_i * 60 + 20), 0.8, 0, 0, 0, DEMO_W, DEMO_H);
                demo_shader(#c9d3e4, 1, undefined, 1);
                _r.model.submit(-1, _r.level);
                demo_view_end();
            }
        }
        else
        {
            draw_clear(c_black);
            demo_view_begin(0, 30, 0, 0, 0, 0, DEMO_W, DEMO_H, 40);
            if (_r.model != undefined)
            {
                demo_shader(#c9d3e4, 1, _r.model.unpack);
                for (var _i = 0; _i < copies; _i++)
                {
                    matrix_set(matrix_world, matrix_build((_i mod 20 - 9.5) * 3.4, 0, (_i div 20 - 2) * 6, 0, 0, _i * 33, 1, 1, 1));
                    _r.model.submit(-1, _r.level);
                }
            }
            demo_view_end();
        }
        surface_reset_target();
        surface_getpixel(surface, DEMO_W div 2, DEMO_H div 2);
        return get_timer() - _t;
    };
    static step = function(_seconds) {};
    static scene = function()
    {
        // one of them in each frame, in turns: what slows the computer down for a while slows all of them down
        if (done) return;
        var _r = rows[index], _t = measure(_r);
        if (round_now > 1) array_push(_r.times, _t); // two rounds to get warm
        index++;
        if (index < array_length(rows)) return;
        index = 0;
        round_now++;
        if (round_now < rounds + 2) return;
        done = true;
        var _os = os_get_info(), _card = "";
        if (ds_exists(_os, ds_type_map))
        {
            _card = _os[? "video_adapter_description"] ?? _os[? "gl_renderer_string"] ?? "";
            ds_map_destroy(_os);
        }
        var _line = $"GMO: speed, {copies} helmets, {rounds} rounds, middle value (lowest to highest quarter): {_card}";
        show_debug_message(_line);
        log = [_line];
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            _r = rows[_i];
            array_sort(_r.times, true);
            var _n = array_length(_r.times);
            _r.time = _r.times[_n div 2];
            _line = $"GMO: speed {_r.name}: {string_format(_r.time / 1000, 1, 2)} ms ({string_format(_r.times[_n div 4] / 1000, 1, 2)} to {string_format(_r.times[(_n * 3) div 4] / 1000, 1, 2)})";
            show_debug_message(_line);
            array_push(log, _line);
        }
    };
    log = [];
    static draw = function()
    {
        demo_text(DEMO_W / 2, 54, done ? $"{copies} small helmets, {demo_count(copies * 23358)} triangles in full detail. Shorter is better" : $"Measuring: {round_now} of {rounds + 2} rounds", DEMO_SOFT, 20, fa_center);
        var _most = [1, 1, 1];
        for (var _i = 0; _i < array_length(rows); _i++) _most[rows[_i].kind] = max(_most[rows[_i].kind], rows[_i].time);
        var _y = 92;
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i];
            if (_i > 0 && _r.kind != rows[_i - 1].kind)
            {
                _y += 4;
                demo_text(40, _y, _r.kind == 1 ? "One helmet as large as the screen, much work for each pixel, from 6 sides" : "576 helmets near and far, as on the page \"By distance\"", DEMO_SOFT, 20);
                _y += 28;
            }
            demo_text(40, _y, _r.name, DEMO_TEXT, 24);
            demo_round(460, _y + 5, 600, 22, #171d2a, 8);
            if (done)
            {
                demo_round(460, _y + 5, max(6, 600 * _r.time / _most[_r.kind]), 22, _r.kind == 1 ? DEMO_HOT : (_r.level > 0 ? DEMO_GOOD : DEMO_COOL), 8);
                demo_text(1076, _y, $"{string_format(_r.time / 1000, 1, 2)} ms", c_white, 24);
            }
            _y += 34;
        }
        if (done && demo_button(DEMO_W - 192, 8, 180, 50, "Again"))
        {
            done = false;
            round_now = 0;
            for (var _i = 0; _i < array_length(rows); _i++) rows[_i].times = [];
        }
    };
    static clean = function()
    {
        for (var _i = 0; _i < array_length(models); _i++) models[_i].destroy();
        field.clean();
        if (surface_exists(surface)) surface_free(surface);
    };
}

/// The self-test's lines
function DemoTestsPage() constructor
{
    title = "Self-test";
    if (!variable_global_exists("mo_state") || global.mo_state.done) mo_tests_start();
    static step = function(_seconds) {};
    static scene = function() { mo_tests_step(); }; // some parts draw
    static draw = function()
    {
        var _t = global.mo_state, _n = array_length(_t.lines), _first = max(0, _n - 25);
        demo_round(24, 72, 1232, 590, DEMO_PANEL, 18);
        draw_set_font(fnt_mo_mono);
        for (var _i = _first; _i < _n; _i++)
        {
            var _bad = string_pos("FAILED", _t.lines[_i]) > 0, _c = _bad ? DEMO_BAD : (string_char_at(_t.lines[_i], 1) == " " ? DEMO_SOFT : DEMO_TEXT);
            draw_text_transformed_color(44, 80 + (_i - _first) * 23, string_copy(_t.lines[_i], 1, 120), 0.7, 0.7, 0, _c, _c, _c, _c, 1);
        }
        demo_text(DEMO_W / 2, 670, _t.done ? (_t.failed == 0 ? $"All {_t.passed} checks passed" : $"{_t.failed} of {_t.passed + _t.failed} checks failed") : $"{_t.part}... {_t.passed} checks passed so far", _t.failed > 0 ? DEMO_BAD : (_t.done ? DEMO_GOOD : DEMO_SOFT), 28, fa_center);
    };
    static clean = function() {};
}
