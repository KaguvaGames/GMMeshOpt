// GMMeshOpt: the functions most games use, on top of GMMeshOpt_API. Copy this script with the extension.
//
// A mesh is a number. Functions that fail return a negative number (a MeshoptError), or undefined where a struct or an array is
// expected, and meshopt_last_error() says why.
//
//     var _mesh = meshopt_mesh_create(buffer, format);   // triangles as vertex_submit draws them
//     meshopt_mesh_build_levels(_mesh, 4);               // up to 4 levels, each with half the triangles of the one before
//     meshopt_mesh_optimize(_mesh);
//     model = new MeshoptModel(_mesh);                   // one vertex buffer with all levels
//     meshopt_mesh_destroy(_mesh);
//     ...
//     model.submit(texture, model.pick(distance, meshopt_focal(view_height, fov)));

// ------------------------------------------------------------------------------------------------------------------ layouts

/// @func meshopt_layout_from_format(format)
/// @desc Describes the vertices of a GameMaker vertex format. The functions that take a layout also take the format itself: use
///       this one when you make many meshes.
///       The first colour is a colour; more of them (often numbers of bones) are copied without a look at them, like all else
///       that is no position, normal or pair of texture coordinates.
/// @param {Id.VertexFormat} format
/// @returns {Array<Real>} a layout, or undefined
function meshopt_layout_from_format(_format)
{
    if (!vertex_format_exists(_format)) return undefined;
    var _info = vertex_format_get_info(_format), _layout = [_info.stride], _position = false, _normal = false, _colour = false;
    for (var _i = 0; _i < _info.num_elements; _i++)
    {
        var _e = _info.elements[_i], _kind = MeshoptAttribute.Other, _type = MeshoptType.Bytes4;
        switch (_e.type)
        {
            case vertex_type_float1: _type = MeshoptType.Float1; break;
            case vertex_type_float2: _type = MeshoptType.Float2; break;
            case vertex_type_float3: _type = MeshoptType.Float3; break;
            case vertex_type_float4: _type = MeshoptType.Float4; break;
        }
        if (_e.usage == vertex_usage_position && !_position && (_type == MeshoptType.Float2 || _type == MeshoptType.Float3))
        {
            _kind = MeshoptAttribute.Position;
            _position = true;
        }
        else if (_e.usage == vertex_usage_normal && !_normal && _type == MeshoptType.Float3)
        {
            _kind = MeshoptAttribute.Normal;
            _normal = true;
        }
        else if (_e.usage == vertex_usage_colour && !_colour && _type == MeshoptType.Bytes4)
        {
            _kind = MeshoptAttribute.Colour;
            _colour = true;
        }
        else if (_e.usage == vertex_usage_texcoord && _type == MeshoptType.Float2) _kind = MeshoptAttribute.Texcoord;
        array_push(_layout, _kind, _type, _e.offset);
    }
    return _layout;
}

/// @func meshopt_layout_create(attributes)
/// @desc A layout for vertices that no vertex format describes.
///       meshopt_layout_create([[MeshoptAttribute.Position, MeshoptType.Float3], [MeshoptAttribute.Normal, MeshoptType.Float3]])
/// @param {Array} attributes [kind, type] of each, in the order of the bytes
/// @returns {Array<Real>}
function meshopt_layout_create(_attributes)
{
    var _layout = [0], _at = 0;
    for (var _i = 0; _i < array_length(_attributes); _i++)
    {
        var _type = _attributes[_i][1];
        array_push(_layout, _attributes[_i][0], _type, _at);
        _at += _type == MeshoptType.Bytes4 ? 4 : _type * 4;
    }
    _layout[0] = _at;
    return _layout;
}

/// @ignore
function __meshopt_layout(_layout)
{
    return is_array(_layout) ? _layout : (meshopt_layout_from_format(_layout) ?? []);
}

/// @func meshopt_mesh_get_format(mesh)
/// @desc The vertex format of a mesh, for vertex_create_buffer_from_buffer. Vertex buffers need it as long as they are drawn.
///       Meshes with the same attributes get the same one; it is kept until the game ends: don't delete it.
///       In a shader, the attributes of a packed mesh are in_Colour0 (x, y), in_Colour1 (z, normal), then one in_Colour for each
///       texture coordinate and colour: see "Packed vertices" in the guide.
/// @param {Real} mesh
/// @returns {Id.VertexFormat} or undefined
function meshopt_mesh_get_format(_mesh)
{
    static _types = [0, vertex_type_float1, vertex_type_float2, vertex_type_float3, vertex_type_float4];
    static _formats = {};
    var _l = __meshopt_mesh_layout(_mesh);
    if (array_length(_l) == 0) return undefined;
    var _packed = meshopt_mesh_get_info(_mesh).packed, _key = $"{_packed} {_l}";
    if (_formats[$ _key] != undefined) return _formats[$ _key];
    vertex_format_begin();
    for (var _i = 1; _i < array_length(_l); _i += 3)
    {
        var _kind = _l[_i], _type = _l[_i + 1];
        if (_type == MeshoptType.Bytes4) vertex_format_add_colour();
        else if (_kind == MeshoptAttribute.Position)
        {
            if (_type == MeshoptType.Float2) vertex_format_add_position();
            else vertex_format_add_position_3d();
        }
        else if (_kind == MeshoptAttribute.Normal) vertex_format_add_normal();
        else vertex_format_add_custom(_types[_type], vertex_usage_texcoord);
    }
    var _format = vertex_format_end();
    _formats[$ _key] = _format;
    return _format;
}

// ------------------------------------------------------------------------------------------------------------------- meshes

/// @func meshopt_mesh_create(buffer, layout, [offset], [vertex_count], [primitive])
/// @desc Reads triangles as GameMaker draws them: 3 vertices for each. Equal vertices are kept only once.
/// @param {Id.Buffer} buffer
/// @param {Array<Real>|Id.VertexFormat} layout the vertex format, or a layout
/// @param {Real} [offset] in bytes
/// @param {Real} [vertex_count] -1 = to the end of the buffer
/// @param {Constant.PrimitiveType} [primitive] pr_trianglelist or pr_trianglestrip
/// @returns {Real} a mesh (destroy it with meshopt_mesh_destroy), or a negative MeshoptError
function meshopt_mesh_create(_buffer, _layout, _offset = 0, _vertex_count = -1, _primitive = pr_trianglelist)
{
    return __meshopt_mesh_create(_buffer, _offset, _vertex_count, __meshopt_layout(_layout), _primitive == pr_trianglestrip);
}

/// @func meshopt_mesh_create_indexed(vertices, vertex_offset, vertex_count, layout, indices, index_offset, index_count, index_type, [primitive])
/// @desc Reads a mesh that has an index buffer, as model files have.
/// @param {Id.Buffer} vertices
/// @param {Real} vertex_offset in bytes
/// @param {Real} vertex_count
/// @param {Array<Real>|Id.VertexFormat} layout
/// @param {Id.Buffer} indices may be the same buffer
/// @param {Real} index_offset in bytes
/// @param {Real} index_count
/// @param {Real} index_type a MeshoptIndex
/// @param {Constant.PrimitiveType} [primitive] pr_trianglelist or pr_trianglestrip
/// @returns {Real} a mesh, or a negative MeshoptError
function meshopt_mesh_create_indexed(_vertices, _vertex_offset, _vertex_count, _layout, _indices, _index_offset, _index_count, _index_type, _primitive = pr_trianglelist)
{
    return __meshopt_mesh_create_indexed(_vertices, _vertex_offset, _vertex_count, __meshopt_layout(_layout), _indices, _index_offset, _index_count, _index_type, _primitive == pr_trianglestrip);
}

/// @func meshopt_mesh_create_from_vertex_buffer(vertex_buffer, format, [primitive])
/// @desc Reads a vertex buffer. GameMaker can't give out the content of a frozen one: do this before vertex_freeze.
/// @param {Id.VertexBuffer} vertex_buffer
/// @param {Array<Real>|Id.VertexFormat} format
/// @param {Constant.PrimitiveType} [primitive]
/// @returns {Real} a mesh, or a negative MeshoptError
function meshopt_mesh_create_from_vertex_buffer(_vertex_buffer, _format, _primitive = pr_trianglelist)
{
    var _count = vertex_get_number(_vertex_buffer), _buffer = buffer_create_from_vertex_buffer(_vertex_buffer, buffer_fixed, 1);
    var _mesh = meshopt_mesh_create(_buffer, _format, 0, _count, _primitive);
    buffer_delete(_buffer);
    return _mesh;
}

/// @func meshopt_mesh_optimize(mesh, [what], [overdraw_threshold])
/// @desc Puts triangles and vertices of all levels in a better order. The picture stays the same. Do it last, after the levels.
/// @param {Real} mesh
/// @param {Real} [what] MeshoptOptimize values, added together
/// @param {Real} [overdraw_threshold] how much worse the use of the vertex cache may get for less overdraw: 1.05 = 5 %
/// @returns {Real} a MeshoptError
function meshopt_mesh_optimize(_mesh, _what = MeshoptOptimize.All, _overdraw_threshold = 1.05)
{
    return __meshopt_mesh_optimize(_mesh, _what, _overdraw_threshold);
}

// ------------------------------------------------------------------------------------------------------------------- levels

/// @ignore
function __meshopt_weights(_o) { return [_o[$ "normal"] ?? 0.5, _o[$ "texcoord"] ?? 0, _o[$ "colour"] ?? 0.5]; }

/// @func meshopt_mesh_simplify(mesh, triangles, [options])
/// @desc Adds one level with fewer triangles. It has at least as many as asked for: the shape, open borders and seams set limits.
///       Options, all optional: error (about how far the surface may move, in units of the model; -1 = any), flags
///       (MeshoptSimplify values), from_level (0), and how much changes of attributes count: normal (0.5), colour (0.5), texcoord (0).
/// @param {Real} mesh
/// @param {Real} triangles 0 = as few as the error allows
/// @param {Struct} [options]
/// @returns {Real} the number of the new level, or a negative MeshoptError
function meshopt_mesh_simplify(_mesh, _triangles, _options = {})
{
    return __meshopt_mesh_add_level(_mesh, _options[$ "from_level"] ?? 0, _triangles, _options[$ "error"] ?? -1, _options[$ "flags"] ?? MeshoptSimplify.Prune, __meshopt_weights(_options));
}

/// @func meshopt_mesh_build_levels(mesh, [count], [ratio], [options])
/// @desc Builds a chain of levels, each from the full mesh. Levels that the mesh had are replaced. Fewer come out when the mesh
///       can't be made much simpler.
/// @param {Real} mesh
/// @param {Real} [count] at most so many, not counting the full mesh
/// @param {Real} [ratio] triangles of each level, compared with the one before
/// @param {Struct} [options] error, flags, normal, colour, texcoord: as in meshopt_mesh_simplify
/// @returns {Real} how many levels were made, or a negative MeshoptError
function meshopt_mesh_build_levels(_mesh, _count = 4, _ratio = 0.5, _options = {})
{
    return __meshopt_mesh_build_levels(_mesh, _count, _ratio, _options[$ "error"] ?? -1, _options[$ "flags"] ?? MeshoptSimplify.Prune, __meshopt_weights(_options));
}

/// @func meshopt_mesh_build_levels_async(mesh, count, ratio, options, callback)
/// @desc The same in the background, while the game goes on. Until the callback, the mesh can be read but not changed. On HTML5
///       the work is done at once (browsers give extensions no threads without special server settings); the callback still comes.
/// @param {Real} mesh
/// @param {Real} count
/// @param {Real} ratio
/// @param {Struct} options
/// @param {Function} callback function(mesh, made, message): made = how many levels, or a negative MeshoptError
/// @returns {Real} a MeshoptError. If it isn't Ok, no callback comes
function meshopt_mesh_build_levels_async(_mesh, _count, _ratio, _options, _callback)
{
    return __meshopt_mesh_build_levels_async(_mesh, _count, _ratio, _options[$ "error"] ?? -1, _options[$ "flags"] ?? MeshoptSimplify.Prune, __meshopt_weights(_options), method({ callback: _callback }, function(_mesh, _made, _message)
    {
        // it may have been destroyed after its levels were ready
        if (_made >= 0 && !meshopt_mesh_exists(_mesh)) callback(_mesh, MeshoptError.InvalidHandle, "the mesh was destroyed");
        else callback(_mesh, _made, _message);
    }));
}

/// @func meshopt_focal(view_height, fov_y)
/// @desc How many pixels something of size 1 has at distance 1. For meshopt_pick_level and MeshoptModel.pick.
/// @param {Real} view_height height of the view in pixels
/// @param {Real} fov_y its vertical field of view in degrees
/// @returns {Real}
function meshopt_focal(_view_height, _fov_y)
{
    return _view_height / (2 * dtan(abs(_fov_y) / 2));
}

/// @func meshopt_pick_level(errors, distance, focal, [pixels], [current])
/// @desc The coarsest level whose error is at most so many pixels large on the screen.
/// @param {Array<Real>} errors of each level, the full mesh first (0)
/// @param {Real} distance from the camera to the nearest point of the model, in its units (divide it by the model's scale)
/// @param {Real} focal from meshopt_focal
/// @param {Real} [pixels] the error that may be seen
/// @param {Real} [current] the level that is drawn now: it is left a little later, so that a model at the limit doesn't flicker
/// @returns {Real}
function meshopt_pick_level(_errors, _distance, _focal, _pixels = 1, _current = -1)
{
    var _most = _pixels * max(_distance, 0);
    for (var _i = array_length(_errors) - 1; _i > 0; _i--)
        if (_errors[_i] * _focal * (_i == _current ? 0.85 : 1) <= _most) return _i;
    return 0;
}

// ------------------------------------------------------------------------------------------------------------------- output

/// @ignore
/// A new buffer with the bytes that the extension holds ready. _size: what the function before this one returned
function __meshopt_take(_size)
{
    if (_size < 0) return _size;
    var _buffer = buffer_create(max(1, _size), buffer_fixed, 1);
    if (_size > 0) __meshopt_held_read(_buffer, 0);
    buffer_set_used_size(_buffer, _size); // the extension's writes don't move it
    return _buffer;
}

/// @func meshopt_mesh_to_buffer(mesh, [level], [output])
/// @desc The triangles of a level as bytes.
/// @param {Real} mesh
/// @param {Real} [level]
/// @param {Real} [output] a MeshoptOutput
/// @returns {Id.Buffer} a new buffer of exactly the right size (delete it with buffer_delete), or a negative MeshoptError
function meshopt_mesh_to_buffer(_mesh, _level = 0, _output = MeshoptOutput.List)
{
    return __meshopt_take(__meshopt_hold_output(_mesh, _level, _output));
}

/// @func meshopt_mesh_write(mesh, level, output, buffer, offset)
/// @desc Like meshopt_mesh_to_buffer, into a buffer that you have already. It must be large enough.
/// @param {Real} mesh
/// @param {Real} level
/// @param {Real} output a MeshoptOutput
/// @param {Id.Buffer} buffer
/// @param {Real} offset in bytes
/// @returns {Real} the bytes written, or a negative MeshoptError
function meshopt_mesh_write(_mesh, _level, _output, _buffer, _offset)
{
    var _size = __meshopt_hold_output(_mesh, _level, _output);
    if (_size < 0) return _size;
    var _used = buffer_get_used_size(_buffer), _result = __meshopt_held_read(_buffer, _offset);
    if (_result < 0) return _result;
    buffer_set_used_size(_buffer, max(_used, _offset + _size));
    return _size;
}

/// @func meshopt_mesh_to_vertex_buffer(mesh, [level], [output], [format], [freeze])
/// @desc A vertex buffer of one level. Draw it with the primitive that belongs to the output: pr_trianglelist, pr_trianglestrip or
///       pr_linelist.
/// @param {Real} mesh
/// @param {Real} [level]
/// @param {Real} [output] MeshoptOutput.List, Strip or Lines
/// @param {Id.VertexFormat} [format] the one that the mesh was made with. undefined = the one that meshopt_mesh_get_format gives
/// @param {Bool} [freeze]
/// @returns {Id.VertexBuffer} or a negative MeshoptError
function meshopt_mesh_to_vertex_buffer(_mesh, _level = 0, _output = MeshoptOutput.Strip, _format = undefined, _freeze = true)
{
    var _size = __meshopt_hold_output(_mesh, _level, _output > MeshoptOutput.Lines ? -1 : _output);
    if (_size < 0) return _size;
    var _buffer = __meshopt_take(_size), _vb = vertex_create_buffer_from_buffer(_buffer, _format ?? meshopt_mesh_get_format(_mesh));
    buffer_delete(_buffer);
    if (_freeze) vertex_freeze(_vb);
    return _vb;
}

/// @func MeshoptModel(mesh, [format], [output], [freeze])
/// @desc All levels of a mesh in one vertex buffer, ready to draw. The mesh may be destroyed afterwards.
///       submit(texture, [level]) draws, with "primitive"; pick(distance, focal, [pixels], [current]) chooses a level; destroy() frees it.
///       levels: { first, count (vertices), triangles, error } of each; errors; x, y, z, radius: a ball around the model; unpack: for
///       the shader of a packed mesh; bytes: size of the vertex buffer; error: undefined, or why it could not be made.
/// @param {Real} mesh
/// @param {Id.VertexFormat} [format] undefined = the one that meshopt_mesh_get_format gives
/// @param {Real} [output] MeshoptOutput.Strip or List. undefined = the smaller one: strips, except for models with flat shading or many
///       loose parts, whose triangles share few vertices
/// @param {Bool} [freeze]
function MeshoptModel(_mesh, _format = undefined, _output = undefined, _freeze = true) constructor
{
    levels = [];
    errors = [];
    vertex_buffer = -1;
    bytes = 0;
    error = undefined;
    primitive = pr_trianglelist;
    x = 0;
    y = 0;
    z = 0;
    radius = 0;
    unpack = undefined;

    /// Draws a level. Set the shader and the world matrix before
    static submit = function(_texture, _level = 0)
    {
        if (vertex_buffer == -1) return;
        var _l = levels[clamp(_level, 0, array_length(levels) - 1)];
        vertex_submit_ext(vertex_buffer, primitive, _texture, _l.first, _l.count);
    };
    /// _distance: from the camera to the middle of the model, in its units (divide it by the model's scale)
    static pick = function(_distance, _focal, _pixels = 1, _current = -1)
    {
        return meshopt_pick_level(errors, _distance - radius, _focal, _pixels, _current);
    };
    static destroy = function()
    {
        if (vertex_buffer != -1) vertex_delete_buffer(vertex_buffer);
        vertex_buffer = -1;
    };

    var _info = meshopt_mesh_get_info(_mesh);
    if (_info == undefined)
    {
        error = meshopt_last_error();
        return;
    }
    var _b = _info.bounds, _parts = [];
    x = (_b[0] + _b[3]) / 2;
    y = (_b[1] + _b[4]) / 2;
    z = (_b[2] + _b[5]) / 2;
    radius = point_distance_3d(_b[0], _b[1], _b[2], _b[3], _b[4], _b[5]) / 2;
    unpack = _info.packed ? _info.unpack : undefined;
    if (_output == undefined)
    {
        var _list = 0, _strip = 0;
        for (var _i = 0; _i < _info.levels; _i++)
        {
            _list += meshopt_mesh_get_level(_mesh, _i).triangles * 3 * _info.stride;
            _strip += __meshopt_hold_output(_mesh, _i, MeshoptOutput.Strip);
        }
        _output = _strip < _list ? MeshoptOutput.Strip : MeshoptOutput.List;
    }
    if (_output == MeshoptOutput.Strip) primitive = pr_trianglestrip;
    else _output = MeshoptOutput.List;
    for (var _i = 0; _i < _info.levels && error == undefined; _i++)
    {
        var _part = meshopt_mesh_to_buffer(_mesh, _i, _output), _l = meshopt_mesh_get_level(_mesh, _i);
        if (is_numeric(_part) && _part < 0)
        {
            error = meshopt_last_error();
            break;
        }
        array_push(_parts, _part);
        array_push(levels, { first: bytes div _info.stride, count: buffer_get_size(_part) div _info.stride, triangles: _l.triangles, error: _l.error });
        array_push(errors, _l.error);
        bytes += buffer_get_size(_part);
    }
    if (error == undefined)
    {
        var _all = buffer_create(bytes, buffer_fixed, 1);
        for (var _i = 0; _i < array_length(_parts); _i++) buffer_copy(_parts[_i], 0, buffer_get_size(_parts[_i]), _all, levels[_i].first * _info.stride);
        vertex_buffer = vertex_create_buffer_from_buffer(_all, _format ?? meshopt_mesh_get_format(_mesh));
        buffer_delete(_all);
        if (_freeze) vertex_freeze(vertex_buffer);
    }
    for (var _i = 0; _i < array_length(_parts); _i++) buffer_delete(_parts[_i]);
}

// -------------------------------------------------------------------------------------------------------------- small numbers

/// @func meshopt_mesh_quantize(mesh, [position_bits], [normal_bits], [texcoord_bits], [other_bits])
/// @desc Rounds the numbers of the vertices. They keep their format, so every shader still works and vertex buffers stay as large;
///       files get smaller, and vertices that become equal are merged. 0 bits = no change.
/// @param {Real} mesh
/// @param {Real} [position_bits] steps in the largest side of the model: 14 = at least 8192
/// @param {Real} [normal_bits] 8 = steps of 1/128
/// @param {Real} [texcoord_bits] 12 = steps of 1/4096: a pixel of a texture with 4096 pixels
/// @param {Real} [other_bits] precise digits (bits) of all other floats
/// @returns {Real} a MeshoptError
function meshopt_mesh_quantize(_mesh, _position_bits = 14, _normal_bits = 8, _texcoord_bits = 12, _other_bits = 12)
{
    return __meshopt_mesh_quantize(_mesh, _position_bits, _normal_bits, _texcoord_bits, _other_bits);
}

/// @func meshopt_mesh_pack(mesh)
/// @desc A second mesh with packed vertices: position and normal together in 8 bytes instead of 24, texture coordinates in 4 instead
///       of 8. It needs a shader that unpacks them: see "Packed vertices" in the guide. All levels come along.
/// @param {Real} mesh
/// @returns {Real} the new mesh, or a negative MeshoptError
function meshopt_mesh_pack(_mesh) { return __meshopt_mesh_pack(_mesh); }

/// @func meshopt_mesh_get_layout(mesh)
/// @param {Real} mesh
/// @returns {Array<Real>} [bytes of a vertex, then kind, type and offset of each attribute], or undefined
function meshopt_mesh_get_layout(_mesh)
{
    var _l = __meshopt_mesh_layout(_mesh);
    return array_length(_l) == 0 ? undefined : _l;
}

// -------------------------------------------------------------------------------------------------------------------- files

/// @func meshopt_mesh_save(mesh)
/// @desc The mesh with all its levels, compressed. buffer_compress makes it a little smaller still. After loading, a triangle may
///       start at another of its three corners; it looks the same.
/// @param {Real} mesh
/// @returns {Id.Buffer} a new buffer of exactly the right size, or a negative MeshoptError
function meshopt_mesh_save(_mesh) { return __meshopt_take(__meshopt_hold_file(_mesh)); }

/// @func meshopt_mesh_load(buffer, [offset], [size])
/// @desc Reads what meshopt_mesh_save made. Damaged data is refused.
/// @param {Id.Buffer} buffer
/// @param {Real} [offset] in bytes
/// @param {Real} [size] in bytes; -1 = to the end of the buffer
/// @returns {Real} a mesh, or a negative MeshoptError
function meshopt_mesh_load(_buffer, _offset = 0, _size = -1) { return __meshopt_mesh_load(_buffer, _offset, _size); }

/// @func meshopt_mesh_save_file(mesh, file_name)
/// @param {Real} mesh
/// @param {String} file_name in the game's save area
/// @returns {Real} the size of the file in bytes, or a negative MeshoptError
function meshopt_mesh_save_file(_mesh, _file_name)
{
    var _buffer = meshopt_mesh_save(_mesh);
    if (is_numeric(_buffer) && _buffer < 0) return _buffer;
    var _size = buffer_get_size(_buffer);
    buffer_save(_buffer, _file_name);
    buffer_delete(_buffer);
    return _size;
}

/// @func meshopt_mesh_load_file(file_name)
/// @param {String} file_name an included file, or one in the save area
/// @returns {Real} a mesh, or a negative MeshoptError (also when the file is not there)
function meshopt_mesh_load_file(_file_name)
{
    if (!file_exists(_file_name)) return MeshoptError.InvalidData;
    var _buffer = buffer_load(_file_name);
    if (!buffer_exists(_buffer)) return MeshoptError.InvalidData;
    var _mesh = meshopt_mesh_load(_buffer);
    buffer_delete(_buffer);
    return _mesh;
}

/// @func meshopt_encode(buffer, offset, codec, count, size)
/// @desc Compresses vertices or indices in meshoptimizer's own format, without a header: remember count and size.
/// @param {Id.Buffer} buffer
/// @param {Real} offset in bytes
/// @param {Real} codec a MeshoptCodec. Triangles come back in the same order, but a triangle may start at another corner
/// @param {Real} count of vertices or indices
/// @param {Real} size bytes of a vertex (4 to 256, in steps of 4) or of an index (2 or 4)
/// @returns {Id.Buffer} a new buffer, or a negative MeshoptError
function meshopt_encode(_buffer, _offset, _codec, _count, _size) { return __meshopt_take(__meshopt_hold_encoded(_buffer, _offset, _codec, _count, _size)); }

/// @func meshopt_decode(buffer, offset, bytes, codec, count, size, [filter])
/// @desc Unpacks what meshopt_encode made, and the data of glTF files with EXT_meshopt_compression.
/// @param {Id.Buffer} buffer
/// @param {Real} offset in bytes
/// @param {Real} bytes of the packed data; -1 = to the end of the buffer
/// @param {Real} codec a MeshoptCodec
/// @param {Real} count of vertices or indices
/// @param {Real} size bytes of one
/// @param {Real} [filter] a MeshoptFilter, as the glTF file says
/// @returns {Id.Buffer} a new buffer, or a negative MeshoptError
function meshopt_decode(_buffer, _offset, _bytes, _codec, _count, _size, _filter = MeshoptFilter.None)
{
    return __meshopt_take(__meshopt_hold_decoded(_buffer, _offset, _bytes, _codec, _count, _size, _filter));
}
