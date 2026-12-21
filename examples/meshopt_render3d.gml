// GMMeshOpt with GMRender3D, which has index buffers: here a better order of the triangles saves work on the graphics card, and no
// strips are needed. Copy this script into a project that has both extensions.

/// @func meshopt_render3d_format(mesh)
/// @returns {Real} the Render3DVertex values of a mesh, or 0 when GMRender3D has no such vertices
function meshopt_render3d_format(_mesh)
{
    // the order that GMRender3D wants: position, normal, colour, texture coordinate, tangent, second texture coordinate
    static _kinds = [MeshoptAttribute.Position, MeshoptAttribute.Normal, MeshoptAttribute.Colour, MeshoptAttribute.Texcoord, MeshoptAttribute.Other, MeshoptAttribute.Texcoord];
    static _types = [MeshoptType.Float3, MeshoptType.Float3, MeshoptType.Bytes4, MeshoptType.Float2, MeshoptType.Float4, MeshoptType.Float2];
    var _l = meshopt_mesh_get_layout(_mesh), _flags = 0, _next = 0;
    if (_l == undefined) return 0;
    for (var _i = 1; _i < array_length(_l); _i += 3)
    {
        while (_next < 6 && (_kinds[_next] != _l[_i] || _types[_next] != _l[_i + 1])) _next++;
        if (_next == 6) return 0;
        _flags += 1 << _next;
        _next++;
    }
    return _flags;
}

/// @func meshopt_render3d_create(mesh)
/// @desc A GMRender3D mesh for each level.
/// @param {Real} mesh with levels, after meshopt_mesh_optimize
/// @returns {Array<Real>} handles for render3d_node_create_mesh, the full mesh first; [] when it failed
function meshopt_render3d_create(_mesh)
{
    var _format = meshopt_render3d_format(_mesh), _out = [];
    if (_format == 0) return _out;
    var _info = meshopt_mesh_get_info(_mesh);
    for (var _i = 0; _i < _info.levels; _i++)
    {
        // a coarse level needs few of the vertices: it gets its own, without the others
        var _list = meshopt_mesh_to_buffer(_mesh, _i), _own = meshopt_mesh_create(_list, meshopt_mesh_get_layout(_mesh));
        buffer_delete(_list);
        if (_own < 0) break;
        meshopt_mesh_optimize(_own);
        var _v = meshopt_mesh_to_buffer(_own, 0, MeshoptOutput.Vertices), _t = meshopt_mesh_to_buffer(_own, 0, MeshoptOutput.Indices32), _n = meshopt_mesh_get_info(_own);
        var _handle = render3d_mesh_create_buffer(_v, 0, _n.vertices, _format, _t, 0, _n.triangles * 3, Render3DIndex.U32);
        buffer_delete(_v);
        buffer_delete(_t);
        meshopt_mesh_destroy(_own);
        if (_handle == 0) break;
        array_push(_out, _handle);
    }
    return _out;
}

/// @func MeshoptRender3dNode(scene, meshes, errors, radius, material)
/// @desc A thing in the scene that shows one of its levels. Move its node "node"; call pick when the camera has moved.
/// @param {Real} scene
/// @param {Array<Real>} meshes from meshopt_render3d_create
/// @param {Array<Real>} errors of the levels: meshopt_mesh_get_level(mesh, level).error
/// @param {Real} radius of the model
/// @param {Real} material
function MeshoptRender3dNode(_scene, _meshes, _errors, _radius, _material) constructor
{
    node = render3d_node_create(_scene, 0);
    parts = [];
    errors = _errors;
    radius = _radius;
    level = 0;
    for (var _i = 0; _i < array_length(_meshes); _i++)
    {
        parts[_i] = render3d_node_create_mesh(_scene, _meshes[_i], _material);
        render3d_node_set_parent(parts[_i], node, false);
        render3d_node_set(parts[_i], Render3DNode.Visible, _i == 0);
    }

    static show = function(_level)
    {
        if (_level == level) return;
        render3d_node_set(parts[level], Render3DNode.Visible, false);
        render3d_node_set(parts[_level], Render3DNode.Visible, true);
        level = _level;
    };
    /// _distance: from the camera to the node, divided by the node's scale
    static pick = function(_distance, _focal, _pixels = 1) { show(meshopt_pick_level(errors, _distance - radius, _focal, _pixels, level)); };
}
