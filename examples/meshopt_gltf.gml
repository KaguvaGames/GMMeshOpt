// GMMeshOpt with models from GMglTF: detail levels for each part (primitive) of a glTF, GLB, FBX or OBJ model.
// Copy this script into a project that has both extensions.

/// @func meshopt_mesh_create_from_gltf(model, mesh, primitive, flags, [node])
/// @desc A primitive of a GMglTF model as a mesh.
/// @param {Real} model from gltf_load
/// @param {Real} mesh
/// @param {Real} primitive
/// @param {Real} flags GltfVertex values, for example GltfVertex.Basic or GltfVertex.Skinned
/// @param {Real} [node] a node: its place, turn and size are put into the vertices. -1 = leave them as they are
/// @returns {Real} a mesh, or a negative MeshoptError
function meshopt_mesh_create_from_gltf(_model, _mesh, _primitive, _flags, _node = -1)
{
    var _count = gltf_primitive_vertex_count(_model, _mesh, _primitive);
    if (_count <= 0) return MeshoptError.InvalidData;
    var _buffer = buffer_create(_count * gltf_vertex_stride(_flags), buffer_fixed, 4), _result = MeshoptError.InvalidData;
    if (gltf_primitive_write(_model, _mesh, _primitive, _flags, _buffer, 0, 0, _node, _node >= 0) > 0)
    {
        var _format = gltf_vertex_format_create(_flags);
        _result = meshopt_mesh_create(_buffer, _format);
        vertex_format_delete(_format);
    }
    buffer_delete(_buffer);
    return _result;
}

/// @func meshopt_model_create_from_gltf(model, mesh, primitive, flags, [levels], [node], [options])
/// @desc The same, with detail levels, ready to draw with the shaders that draw GMglTF's vertex buffers. Skinned models too: bones
///       and weights stay with their vertices, and even triangles bend better.
///       A model with flat shading (no normals in its file) needs options { flags: MeshoptSimplify.Prune + MeshoptSimplify.Permissive }:
///       its triangles share no vertices, and without Permissive no level comes out.
/// @param {Struct} [options] as in meshopt_mesh_simplify
/// @returns {Struct.MeshoptModel} see its error
function meshopt_model_create_from_gltf(_model, _mesh, _primitive, _flags, _levels = 4, _node = -1, _options = undefined)
{
    var _m = meshopt_mesh_create_from_gltf(_model, _mesh, _primitive, _flags, _node);
    if (_m > 0)
    {
        meshopt_mesh_build_levels(_m, _levels, 0.5, _options ?? { flags: MeshoptSimplify.Prune + ((_flags & GltfVertex.Joints) != 0 ? MeshoptSimplify.Regular : 0), texcoord: 0.5 });
        meshopt_mesh_optimize(_m);
    }
    var _result = new MeshoptModel(_m);
    if (_m > 0) meshopt_mesh_destroy(_m);
    return _result;
}
