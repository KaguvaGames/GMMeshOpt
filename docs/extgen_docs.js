/**
 * @function_partial meshopt_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial meshopt_library_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial meshopt_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial meshopt_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial meshopt_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial meshopt_get_mesh_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial meshopt_shutdown
 * @function_end
 */

/**
 * @function_partial meshopt_mesh_exists
 * @param {Real} mesh
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial meshopt_mesh_destroy
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial meshopt_mesh_copy
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial meshopt_mesh_get_info
 * @param {Real} mesh
 * @returns {Struct.MeshoptInfo}
 * @function_end
 */

/**
 * @function_partial meshopt_mesh_get_level
 * @param {Real} mesh
 * @param {Real} level
 * @returns {Struct.MeshoptLevel}
 * @function_end
 */

/**
 * @function_partial meshopt_mesh_get_stats
 * @param {Real} mesh
 * @param {Real} level
 * @returns {Struct.MeshoptStats}
 * @function_end
 */

/**
 * @function_partial meshopt_mesh_level_count
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial meshopt_mesh_remove_levels
 * @param {Real} mesh
 * @param {Real} from_level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_create
 * @param {Buffer} vertices
 * @param {Real} offset
 * @param {Real} count
 * @param {Array[Real]} layout
 * @param {Bool} strip
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_create_indexed
 * @param {Buffer} vertices
 * @param {Real} offset
 * @param {Real} count
 * @param {Array[Real]} layout
 * @param {Buffer} indices
 * @param {Real} index_offset
 * @param {Real} index_count
 * @param {Real} index_type
 * @param {Bool} strip
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_optimize
 * @param {Real} mesh
 * @param {Real} what
 * @param {Real} overdraw_threshold
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_add_level
 * @param {Real} mesh
 * @param {Real} from_level
 * @param {Real} triangles
 * @param {Real} error
 * @param {Real} flags
 * @param {Array[Real]} weights
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_build_levels
 * @param {Real} mesh
 * @param {Real} count
 * @param {Real} ratio
 * @param {Real} error
 * @param {Real} flags
 * @param {Array[Real]} weights
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_build_levels_async
 * @param {Real} mesh
 * @param {Real} count
 * @param {Real} ratio
 * @param {Real} error
 * @param {Real} flags
 * @param {Array[Real]} weights
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_quantize
 * @param {Real} mesh
 * @param {Real} position_bits
 * @param {Real} normal_bits
 * @param {Real} texcoord_bits
 * @param {Real} other_bits
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_pack
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_layout
 * @param {Real} mesh
 * @returns {Array[Real]}
 * @function_end
 */

/**
 * @function_partial __meshopt_hold_output
 * @param {Real} mesh
 * @param {Real} level
 * @param {Real} output
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_hold_file
 * @param {Real} mesh
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_hold_encoded
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} codec
 * @param {Real} count
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_hold_decoded
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} bytes
 * @param {Real} codec
 * @param {Real} count
 * @param {Real} size
 * @param {Real} filter
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_held_read
 * @param {Buffer} destination
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __meshopt_mesh_load
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial MeshoptInfo
 * @member {Real} vertices
 * @member {Real} stride
 * @member {Real} levels
 * @member {Real} triangles
 * @member {Real} source_vertices
 * @member {Real} dropped
 * @member {Bool} busy
 * @member {Bool} packed
 * @member {Array[Real]} bounds
 * @member {Array[Real]} unpack
 * @struct_end
 */

/**
 * @struct_partial MeshoptLevel
 * @member {Real} triangles
 * @member {Real} vertices
 * @member {Real} error
 * @struct_end
 */

/**
 * @struct_partial MeshoptStats
 * @member {Real} triangles
 * @member {Real} vertices
 * @member {Real} list_vertices
 * @member {Real} strip_vertices
 * @member {Real} list_bytes
 * @member {Real} strip_bytes
 * @member {Real} indexed_bytes
 * @member {Real} transforms_per_triangle
 * @member {Real} transforms_per_vertex
 * @member {Real} overdraw
 * @member {Real} overfetch
 * @struct_end
 */

/**
 * @enum_partial MeshoptError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member BufferTooSmall
 * @member InvalidData
 * @member DamagedData
 * @member NotPossible
 * @member Busy
 * @enum_end
 */

/**
 * @enum_partial MeshoptAttribute
 * @member Position
 * @member Normal
 * @member Colour
 * @member Texcoord
 * @member Other
 * @enum_end
 */

/**
 * @enum_partial MeshoptType
 * @member Float1
 * @member Float2
 * @member Float3
 * @member Float4
 * @member Bytes4
 * @enum_end
 */

/**
 * @enum_partial MeshoptOptimize
 * @member Cache
 * @member Overdraw
 * @member Fetch
 * @member All
 * @enum_end
 */

/**
 * @enum_partial MeshoptSimplify
 * @member None
 * @member LockBorder
 * @member Prune
 * @member Regular
 * @member Permissive
 * @member Sloppy
 * @enum_end
 */

/**
 * @enum_partial MeshoptOutput
 * @member List
 * @member Strip
 * @member Lines
 * @member Vertices
 * @member Indices16
 * @member Indices32
 * @enum_end
 */

/**
 * @enum_partial MeshoptIndex
 * @member U16
 * @member U32
 * @enum_end
 */

/**
 * @enum_partial MeshoptCodec
 * @member Vertices
 * @member Triangles
 * @member Indices
 * @enum_end
 */

/**
 * @enum_partial MeshoptFilter
 * @member None
 * @member Octahedral
 * @member Quaternion
 * @member Exponential
 * @enum_end
 */

