/// Tries examples/meshopt_gltf.gml and examples/meshopt_render3d.gml with real models
display_set_gui_size(1280, 720);
window_set_size(1280, 720);
lines = [];
bad = 0;
frame = 0;
check = function(_good, _what)
{
    array_push(lines, (_good ? "ok " : "FAILED ") + _what);
    show_debug_message("GMO: " + lines[array_length(lines) - 1]);
    if (!_good) bad++;
};
finish = function()
{
    array_push(lines, bad == 0 ? "RESULT=PASS" : "RESULT=FAIL");
    var _f = file_text_open_write("gmmeshopt_autotest_log.txt");
    for (var _i = 0; _i < array_length(lines); _i++) file_text_write_string(_f, lines[_i] + "\n");
    file_text_close(_f);
    game_end();
};
exception_unhandled_handler(function(_e)
{
    obj_examples.check(false, _e.longMessage);
    obj_examples.finish();
    return 1;
});

// GMglTF: a plain and a skinned model
gltf = [];
var _files = ["models/avocado.glb", "models/fox.glb"], _flags = [GltfVertex.Position + GltfVertex.Normal + GltfVertex.Texcoord + GltfVertex.Tangent, GltfVertex.Skinned];
for (var _i = 0; _i < 2; _i++)
{
    var _g = gltf_load_included(_files[_i], GltfAxes.ZUpLeftHanded);
    check(_g > 0, $"{_files[_i]} loads: {_g}");
    // the fox has flat shading and only 576 triangles: one more level is what its texture seams allow
    var _m = meshopt_model_create_from_gltf(_g, 0, 0, _flags[_i], 4, -1, _i == 0 ? undefined : { flags: MeshoptSimplify.Prune + MeshoptSimplify.Permissive + MeshoptSimplify.Regular, normal: 0.1 }), _text = "";
    check(_m.error == undefined, $"has levels: {_m.error}");
    for (var _k = 0; _k < array_length(_m.levels); _k++) _text += $" {_m.levels[_k].triangles}";
    check(array_length(_m.levels) >= (_i == 0 ? 5 : 2), $"triangles:{_text}, {gltf_primitive_vertex_count(_g, 0, 0) * gltf_vertex_stride(_flags[_i])} bytes as triangles, {_m.bytes} for all levels");
    gltf[_i] = _m;
    if (_i == 0) avocado = meshopt_mesh_create_from_gltf(_g, 0, 0, _flags[0]);
    gltf_destroy(_g);
}

// GMRender3D: the same avocado and the helmet, with index buffers
check(render3d_init() == Render3DError.Ok, $"GMRender3D starts: {render3d_last_error()}");
scene = render3d_scene_create();
render3d_scene_set_sky_colors(scene, #5a6b8c, #b8c4d8, #30343c);
var _sun = render3d_node_create_light(scene, Render3DLight.Sun);
render3d_node_set_position(_sun, 4, 6, 7);
render3d_node_look_at(_sun, 0, 0, 0);
view = render3d_view_create(scene, 1280, 330);
render3d_view_set_camera(view, 0, 16, 1, 0, 0, 0);
var _meshes = [avocado, demo_helmet()], _formats = [Render3DVertex.Position + Render3DVertex.Normal + Render3DVertex.Texcoord + Render3DVertex.Tangent, Render3DVertex.Position + Render3DVertex.Normal + Render3DVertex.Texcoord];
nodes = [];
for (var _i = 0; _i < 2; _i++)
{
    var _m = _meshes[_i];
    meshopt_mesh_build_levels(_m, 4);
    meshopt_mesh_optimize(_m);
    check(meshopt_render3d_format(_m) == _formats[_i], $"format {meshopt_render3d_format(_m)}");
    var _parts = meshopt_render3d_create(_m), _errors = [], _b = meshopt_mesh_get_info(_m).bounds, _s = _i == 0 ? 2.6 / (_b[5] - _b[2]) : 1;
    check(array_length(_parts) == 5, $"{array_length(_parts)} GMRender3D meshes: {render3d_last_error()}");
    for (var _k = 0; _k < array_length(_parts); _k++) _errors[_k] = meshopt_mesh_get_level(_m, _k).error;
    for (var _k = 0; _k < array_length(_parts); _k++)
    {
        var _n = new MeshoptRender3dNode(scene, _parts, _errors, point_distance_3d(_b[0], _b[1], _b[2], _b[3], _b[4], _b[5]) / 2, 0);
        render3d_node_set_position(_n.node, (_k - 2) * 2.9 + (_i == 0 ? -7.6 : 7.6), 0, _i == 0 ? -1.3 : 0);
        render3d_node_set_scale(_n.node, _s, _s, _s);
        _n.show(_k);
        array_push(nodes, _n);
    }
    meshopt_mesh_destroy(_m);
}
nodes[0].pick(1000000, 500);
check(nodes[0].level == 4, "a far one gets the last level");
nodes[0].pick(0, 500);
check(nodes[0].level == 0, "a near one the full mesh");
check(meshopt_get_mesh_count() == 0, "no mesh is left over");
