// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum MeshoptError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BufferTooSmall = -4,
    InvalidData = -5,
    DamagedData = -6,
    NotPossible = -7,
    Busy = -8
}

enum MeshoptAttribute
{
    Position = 0,
    Normal = 1,
    Colour = 2,
    Texcoord = 3,
    Other = 4
}

enum MeshoptType
{
    Float1 = 1,
    Float2 = 2,
    Float3 = 3,
    Float4 = 4,
    Bytes4 = 5
}

enum MeshoptOptimize
{
    Cache = 1,
    Overdraw = 2,
    Fetch = 4,
    All = 7
}

enum MeshoptSimplify
{
    None = 0,
    LockBorder = 1,
    Prune = 2,
    Regular = 4,
    Permissive = 8,
    Sloppy = 16
}

enum MeshoptOutput
{
    List = 0,
    Strip = 1,
    Lines = 2,
    Vertices = 3,
    Indices16 = 4,
    Indices32 = 5
}

enum MeshoptIndex
{
    U16 = 2,
    U32 = 4
}

enum MeshoptCodec
{
    Vertices = 0,
    Triangles = 1,
    Indices = 2
}

enum MeshoptFilter
{
    None = 0,
    Octahedral = 1,
    Quaternion = 2,
    Exponential = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.MeshoptInfo}
 */
function MeshoptInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3395272813;

    self.vertices = undefined;
    self.stride = undefined;
    self.levels = undefined;
    self.triangles = undefined;
    self.source_vertices = undefined;
    self.dropped = undefined;
    self.busy = undefined;
    self.packed = undefined;
    self.bounds = undefined;
    self.unpack = undefined;

}

/**
 * @returns {Struct.MeshoptLevel}
 */
function MeshoptLevel() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3272843013;

    self.triangles = undefined;
    self.vertices = undefined;
    self.error = undefined;

}

/**
 * @returns {Struct.MeshoptStats}
 */
function MeshoptStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1101993396;

    self.triangles = undefined;
    self.vertices = undefined;
    self.list_vertices = undefined;
    self.strip_vertices = undefined;
    self.list_bytes = undefined;
    self.strip_bytes = undefined;
    self.indexed_bytes = undefined;
    self.transforms_per_triangle = undefined;
    self.transforms_per_vertex = undefined;
    self.overdraw = undefined;
    self.overfetch = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __MeshoptInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MeshoptInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MeshoptInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: vertices, type: Float64
        if (!is_numeric(self.vertices)) show_error($"{_where} :: self.vertices expected number", true);
        buffer_write(_buffer, buffer_f64, self.vertices);

        // field: stride, type: Float64
        if (!is_numeric(self.stride)) show_error($"{_where} :: self.stride expected number", true);
        buffer_write(_buffer, buffer_f64, self.stride);

        // field: levels, type: Float64
        if (!is_numeric(self.levels)) show_error($"{_where} :: self.levels expected number", true);
        buffer_write(_buffer, buffer_f64, self.levels);

        // field: triangles, type: Float64
        if (!is_numeric(self.triangles)) show_error($"{_where} :: self.triangles expected number", true);
        buffer_write(_buffer, buffer_f64, self.triangles);

        // field: source_vertices, type: Float64
        if (!is_numeric(self.source_vertices)) show_error($"{_where} :: self.source_vertices expected number", true);
        buffer_write(_buffer, buffer_f64, self.source_vertices);

        // field: dropped, type: Float64
        if (!is_numeric(self.dropped)) show_error($"{_where} :: self.dropped expected number", true);
        buffer_write(_buffer, buffer_f64, self.dropped);

        // field: busy, type: Bool
        if (!is_bool(self.busy)) show_error($"{_where} :: self.busy expected bool", true);
        buffer_write(_buffer, buffer_bool, self.busy);

        // field: packed, type: Bool
        if (!is_bool(self.packed)) show_error($"{_where} :: self.packed expected bool", true);
        buffer_write(_buffer, buffer_bool, self.packed);

        // field: bounds, type: Float64[]
        if (!is_array(self.bounds)) show_error($"{_where} :: self.bounds expected array", true);
        var __length__ = array_length(self.bounds);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.bounds[_i])) show_error($"{_where} :: self.bounds[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds[_i]);
        }

        // field: unpack, type: Float64[]
        if (!is_array(self.unpack)) show_error($"{_where} :: self.unpack expected array", true);
        var __length__ = array_length(self.unpack);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.unpack[_i])) show_error($"{_where} :: self.unpack[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.unpack[_i]);
        }

    }
}

/**
 * @func __MeshoptInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MeshoptInfo}
 * @ignore
 */
function __MeshoptInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MeshoptInfo();
    with (_inst)
    {
        // field: vertices, type: Float64
        self.vertices = buffer_read(_buffer, buffer_f64);

        // field: stride, type: Float64
        self.stride = buffer_read(_buffer, buffer_f64);

        // field: levels, type: Float64
        self.levels = buffer_read(_buffer, buffer_f64);

        // field: triangles, type: Float64
        self.triangles = buffer_read(_buffer, buffer_f64);

        // field: source_vertices, type: Float64
        self.source_vertices = buffer_read(_buffer, buffer_f64);

        // field: dropped, type: Float64
        self.dropped = buffer_read(_buffer, buffer_f64);

        // field: busy, type: Bool
        self.busy = bool(buffer_read(_buffer, buffer_bool));

        // field: packed, type: Bool
        self.packed = bool(buffer_read(_buffer, buffer_bool));

        // field: bounds, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.bounds = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.bounds[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: unpack, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.unpack = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.unpack[_i] = buffer_read(_buffer, buffer_f64);
        }

    }

    return _inst;
}

/**
 * @func __MeshoptLevel_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MeshoptLevel} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MeshoptLevel_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: triangles, type: Float64
        if (!is_numeric(self.triangles)) show_error($"{_where} :: self.triangles expected number", true);
        buffer_write(_buffer, buffer_f64, self.triangles);

        // field: vertices, type: Float64
        if (!is_numeric(self.vertices)) show_error($"{_where} :: self.vertices expected number", true);
        buffer_write(_buffer, buffer_f64, self.vertices);

        // field: error, type: Float64
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_f64, self.error);

    }
}

/**
 * @func __MeshoptLevel_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MeshoptLevel}
 * @ignore
 */
function __MeshoptLevel_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MeshoptLevel();
    with (_inst)
    {
        // field: triangles, type: Float64
        self.triangles = buffer_read(_buffer, buffer_f64);

        // field: vertices, type: Float64
        self.vertices = buffer_read(_buffer, buffer_f64);

        // field: error, type: Float64
        self.error = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __MeshoptStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.MeshoptStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __MeshoptStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: triangles, type: Float64
        if (!is_numeric(self.triangles)) show_error($"{_where} :: self.triangles expected number", true);
        buffer_write(_buffer, buffer_f64, self.triangles);

        // field: vertices, type: Float64
        if (!is_numeric(self.vertices)) show_error($"{_where} :: self.vertices expected number", true);
        buffer_write(_buffer, buffer_f64, self.vertices);

        // field: list_vertices, type: Float64
        if (!is_numeric(self.list_vertices)) show_error($"{_where} :: self.list_vertices expected number", true);
        buffer_write(_buffer, buffer_f64, self.list_vertices);

        // field: strip_vertices, type: Float64
        if (!is_numeric(self.strip_vertices)) show_error($"{_where} :: self.strip_vertices expected number", true);
        buffer_write(_buffer, buffer_f64, self.strip_vertices);

        // field: list_bytes, type: Float64
        if (!is_numeric(self.list_bytes)) show_error($"{_where} :: self.list_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.list_bytes);

        // field: strip_bytes, type: Float64
        if (!is_numeric(self.strip_bytes)) show_error($"{_where} :: self.strip_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.strip_bytes);

        // field: indexed_bytes, type: Float64
        if (!is_numeric(self.indexed_bytes)) show_error($"{_where} :: self.indexed_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.indexed_bytes);

        // field: transforms_per_triangle, type: Float64
        if (!is_numeric(self.transforms_per_triangle)) show_error($"{_where} :: self.transforms_per_triangle expected number", true);
        buffer_write(_buffer, buffer_f64, self.transforms_per_triangle);

        // field: transforms_per_vertex, type: Float64
        if (!is_numeric(self.transforms_per_vertex)) show_error($"{_where} :: self.transforms_per_vertex expected number", true);
        buffer_write(_buffer, buffer_f64, self.transforms_per_vertex);

        // field: overdraw, type: Float64
        if (!is_numeric(self.overdraw)) show_error($"{_where} :: self.overdraw expected number", true);
        buffer_write(_buffer, buffer_f64, self.overdraw);

        // field: overfetch, type: Float64
        if (!is_numeric(self.overfetch)) show_error($"{_where} :: self.overfetch expected number", true);
        buffer_write(_buffer, buffer_f64, self.overfetch);

    }
}

/**
 * @func __MeshoptStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.MeshoptStats}
 * @ignore
 */
function __MeshoptStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new MeshoptStats();
    with (_inst)
    {
        // field: triangles, type: Float64
        self.triangles = buffer_read(_buffer, buffer_f64);

        // field: vertices, type: Float64
        self.vertices = buffer_read(_buffer, buffer_f64);

        // field: list_vertices, type: Float64
        self.list_vertices = buffer_read(_buffer, buffer_f64);

        // field: strip_vertices, type: Float64
        self.strip_vertices = buffer_read(_buffer, buffer_f64);

        // field: list_bytes, type: Float64
        self.list_bytes = buffer_read(_buffer, buffer_f64);

        // field: strip_bytes, type: Float64
        self.strip_bytes = buffer_read(_buffer, buffer_f64);

        // field: indexed_bytes, type: Float64
        self.indexed_bytes = buffer_read(_buffer, buffer_f64);

        // field: transforms_per_triangle, type: Float64
        self.transforms_per_triangle = buffer_read(_buffer, buffer_f64);

        // field: transforms_per_vertex, type: Float64
        self.transforms_per_vertex = buffer_read(_buffer, buffer_f64);

        // field: overdraw, type: Float64
        self.overdraw = buffer_read(_buffer, buffer_f64);

        // field: overfetch, type: Float64
        self.overfetch = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function meshopt_get_version (no wrapper is required)


// Skipping function meshopt_library_version (no wrapper is required)


// Skipping function meshopt_is_ready (no wrapper is required)


// Skipping function meshopt_last_error_code (no wrapper is required)


// Skipping function meshopt_last_error (no wrapper is required)


// Skipping function meshopt_get_mesh_count (no wrapper is required)


// Skipping function meshopt_shutdown (no wrapper is required)


// Skipping function meshopt_mesh_exists (no wrapper is required)


// Skipping function meshopt_mesh_destroy (no wrapper is required)


// Skipping function meshopt_mesh_copy (no wrapper is required)


/**
 * @param {Real} _mesh
 * @returns {Struct.MeshoptInfo}
 */
function meshopt_mesh_get_info(_mesh)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __meshopt_mesh_get_info(_mesh, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __MeshoptInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _mesh
 * @param {Real} _level
 * @returns {Struct.MeshoptLevel}
 */
function meshopt_mesh_get_level(_mesh, _level)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __meshopt_mesh_get_level(_mesh, _level, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __MeshoptLevel_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _mesh
 * @param {Real} _level
 * @returns {Struct.MeshoptStats}
 */
function meshopt_mesh_get_stats(_mesh, _level)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __meshopt_mesh_get_stats(_mesh, _level, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __MeshoptStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function meshopt_mesh_level_count (no wrapper is required)


// Skipping function meshopt_mesh_remove_levels (no wrapper is required)


/**
 * @param {Id.Buffer} _vertices
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Array[Real]} _layout
 * @param {Bool} _strip
 * @returns {Real}
 */
function __meshopt_mesh_create(_vertices, _offset, _count, _layout, _strip)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _vertices, type: Buffer
    if (!buffer_exists(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _layout, type: Float64[]
    if (!is_array(_layout)) show_error($"{_GMFUNCTION_} :: _layout expected array", true);
    var __length__ = array_length(_layout);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_layout[_i])) show_error($"{_GMFUNCTION_} :: _layout[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _layout[_i]);
    }

    // param: _strip, type: Bool
    if (!is_bool(_strip)) show_error($"{_GMFUNCTION_} :: _strip expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _strip);

    __GMMeshOpt_queue_buffer(buffer_get_address(_vertices), buffer_get_size(_vertices));
    var __return_value__ = ____meshopt_mesh_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _vertices
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Array[Real]} _layout
 * @param {Id.Buffer} _indices
 * @param {Real} _index_offset
 * @param {Real} _index_count
 * @param {Real} _index_type
 * @param {Bool} _strip
 * @returns {Real}
 */
function __meshopt_mesh_create_indexed(_vertices, _offset, _count, _layout, _indices, _index_offset, _index_count, _index_type, _strip)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _vertices, type: Buffer
    if (!buffer_exists(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _layout, type: Float64[]
    if (!is_array(_layout)) show_error($"{_GMFUNCTION_} :: _layout expected array", true);
    var __length__ = array_length(_layout);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_layout[_i])) show_error($"{_GMFUNCTION_} :: _layout[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _layout[_i]);
    }

    // param: _indices, type: Buffer
    if (!buffer_exists(_indices)) show_error($"{_GMFUNCTION_} :: _indices expected Id.Buffer", true);

    // param: _index_offset, type: Float64
    if (!is_numeric(_index_offset)) show_error($"{_GMFUNCTION_} :: _index_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _index_offset);

    // param: _index_count, type: Float64
    if (!is_numeric(_index_count)) show_error($"{_GMFUNCTION_} :: _index_count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _index_count);

    // param: _index_type, type: Float64
    if (!is_numeric(_index_type)) show_error($"{_GMFUNCTION_} :: _index_type expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _index_type);

    // param: _strip, type: Bool
    if (!is_bool(_strip)) show_error($"{_GMFUNCTION_} :: _strip expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _strip);

    __GMMeshOpt_queue_buffer(buffer_get_address(_vertices), buffer_get_size(_vertices));
    __GMMeshOpt_queue_buffer(buffer_get_address(_indices), buffer_get_size(_indices));
    var __return_value__ = ____meshopt_mesh_create_indexed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __meshopt_mesh_optimize (no wrapper is required)


/**
 * @param {Real} _mesh
 * @param {Real} _from_level
 * @param {Real} _triangles
 * @param {Real} _error
 * @param {Real} _flags
 * @param {Array[Real]} _weights
 * @returns {Real}
 */
function __meshopt_mesh_add_level(_mesh, _from_level, _triangles, _error, _flags, _weights)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _mesh, type: Float64
    if (!is_numeric(_mesh)) show_error($"{_GMFUNCTION_} :: _mesh expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mesh);

    // param: _from_level, type: Float64
    if (!is_numeric(_from_level)) show_error($"{_GMFUNCTION_} :: _from_level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _from_level);

    // param: _triangles, type: Float64
    if (!is_numeric(_triangles)) show_error($"{_GMFUNCTION_} :: _triangles expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _triangles);

    // param: _error, type: Float64
    if (!is_numeric(_error)) show_error($"{_GMFUNCTION_} :: _error expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _error);

    // param: _flags, type: Float64
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _flags);

    // param: _weights, type: Float64[]
    if (!is_array(_weights)) show_error($"{_GMFUNCTION_} :: _weights expected array", true);
    var __length__ = array_length(_weights);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_weights[_i])) show_error($"{_GMFUNCTION_} :: _weights[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _weights[_i]);
    }

    var __return_value__ = ____meshopt_mesh_add_level(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _mesh
 * @param {Real} _count
 * @param {Real} _ratio
 * @param {Real} _error
 * @param {Real} _flags
 * @param {Array[Real]} _weights
 * @returns {Real}
 */
function __meshopt_mesh_build_levels(_mesh, _count, _ratio, _error, _flags, _weights)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _mesh, type: Float64
    if (!is_numeric(_mesh)) show_error($"{_GMFUNCTION_} :: _mesh expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mesh);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _ratio, type: Float64
    if (!is_numeric(_ratio)) show_error($"{_GMFUNCTION_} :: _ratio expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ratio);

    // param: _error, type: Float64
    if (!is_numeric(_error)) show_error($"{_GMFUNCTION_} :: _error expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _error);

    // param: _flags, type: Float64
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _flags);

    // param: _weights, type: Float64[]
    if (!is_array(_weights)) show_error($"{_GMFUNCTION_} :: _weights expected array", true);
    var __length__ = array_length(_weights);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_weights[_i])) show_error($"{_GMFUNCTION_} :: _weights[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _weights[_i]);
    }

    var __return_value__ = ____meshopt_mesh_build_levels(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _mesh
 * @param {Real} _count
 * @param {Real} _ratio
 * @param {Real} _error
 * @param {Real} _flags
 * @param {Array[Real]} _weights
 * @param {Function} _callback
 * @returns {Real}
 */
function __meshopt_mesh_build_levels_async(_mesh, _count, _ratio, _error, _flags, _weights, _callback)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMMeshOpt_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _mesh, type: Float64
    if (!is_numeric(_mesh)) show_error($"{_GMFUNCTION_} :: _mesh expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mesh);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _ratio, type: Float64
    if (!is_numeric(_ratio)) show_error($"{_GMFUNCTION_} :: _ratio expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ratio);

    // param: _error, type: Float64
    if (!is_numeric(_error)) show_error($"{_GMFUNCTION_} :: _error expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _error);

    // param: _flags, type: Float64
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _flags);

    // param: _weights, type: Float64[]
    if (!is_array(_weights)) show_error($"{_GMFUNCTION_} :: _weights expected array", true);
    var __length__ = array_length(_weights);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_weights[_i])) show_error($"{_GMFUNCTION_} :: _weights[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _weights[_i]);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = ____meshopt_mesh_build_levels_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __meshopt_mesh_quantize (no wrapper is required)


// Skipping function __meshopt_mesh_pack (no wrapper is required)


/**
 * @param {Real} _mesh
 * @returns {Array[Real]}
 */
function __meshopt_mesh_layout(_mesh)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = ____meshopt_mesh_layout(_mesh, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = buffer_read(__ret_buffer__, buffer_f64);
    }
    return __result__;
}

// Skipping function __meshopt_hold_output (no wrapper is required)


// Skipping function __meshopt_hold_file (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _codec
 * @param {Real} _count
 * @param {Real} _size
 * @returns {Real}
 */
function __meshopt_hold_encoded(_buffer, _offset, _codec, _count, _size)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _codec, type: Float64
    if (!is_numeric(_codec)) show_error($"{_GMFUNCTION_} :: _codec expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _codec);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMMeshOpt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____meshopt_hold_encoded(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _bytes
 * @param {Real} _codec
 * @param {Real} _count
 * @param {Real} _size
 * @param {Real} _filter
 * @returns {Real}
 */
function __meshopt_hold_decoded(_buffer, _offset, _bytes, _codec, _count, _size, _filter)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _bytes, type: Float64
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bytes);

    // param: _codec, type: Float64
    if (!is_numeric(_codec)) show_error($"{_GMFUNCTION_} :: _codec expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _codec);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _filter, type: Float64
    if (!is_numeric(_filter)) show_error($"{_GMFUNCTION_} :: _filter expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _filter);

    __GMMeshOpt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____meshopt_hold_decoded(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _destination
 * @param {Real} _offset
 * @returns {Real}
 */
function __meshopt_held_read(_destination, _offset)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMMeshOpt_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____meshopt_held_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __meshopt_mesh_load(_buffer, _offset, _size)
{
    var __available__ = __GMMeshOpt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMMeshOpt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____meshopt_mesh_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMMeshOpt_get_decoders()
{
    static __decoders__ = [
        __MeshoptInfo_decode,
        __MeshoptLevel_decode,
        __MeshoptStats_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMMeshOpt_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMMeshOpt_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMMeshOpt_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMMeshOpt_is_available()
{
    static __available__ = extension_exists("GMMeshOpt");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export MeshoptError, MeshoptAttribute, MeshoptType, MeshoptOptimize, MeshoptSimplify, MeshoptOutput, MeshoptIndex, MeshoptCodec, MeshoptFilter, MeshoptInfo, MeshoptLevel, MeshoptStats, meshopt_mesh_get_info, meshopt_mesh_get_level, meshopt_mesh_get_stats, __meshopt_mesh_create, __meshopt_mesh_create_indexed, __meshopt_mesh_add_level, __meshopt_mesh_build_levels, __meshopt_mesh_build_levels_async, __meshopt_mesh_layout, __meshopt_hold_encoded, __meshopt_hold_decoded, __meshopt_held_read, __meshopt_mesh_load
