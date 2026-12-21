// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMMeshOptInternal_native.h"
#include "GMMeshOptInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMMeshOpt_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMMeshOpt_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__meshopt_get_version()
{
    static std::string __result;
    __result = meshopt_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__meshopt_library_version()
{
    static std::string __result;
    __result = meshopt_library_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__meshopt_is_ready()
{
    auto&& __result = meshopt_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__meshopt_last_error_code()
{
    auto&& __result = meshopt_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__meshopt_last_error()
{
    static std::string __result;
    __result = meshopt_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__meshopt_get_mesh_count()
{
    auto&& __result = meshopt_get_mesh_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__meshopt_shutdown()
{
    meshopt_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__meshopt_mesh_exists(double mesh)
{
    auto&& __result = meshopt_mesh_exists(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__meshopt_mesh_destroy(double mesh)
{
    auto&& __result = meshopt_mesh_destroy(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__meshopt_mesh_copy(double mesh)
{
    auto&& __result = meshopt_mesh_copy(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__meshopt_mesh_get_info(double mesh, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = meshopt_mesh_get_info(static_cast<double>(mesh));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct MeshoptInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__meshopt_mesh_get_level(double mesh, double level, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = meshopt_mesh_get_level(static_cast<double>(mesh), static_cast<double>(level));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct MeshoptLevel>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__meshopt_mesh_get_stats(double mesh, double level, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = meshopt_mesh_get_stats(static_cast<double>(mesh), static_cast<double>(level));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct MeshoptStats>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__meshopt_mesh_level_count(double mesh)
{
    auto&& __result = meshopt_mesh_level_count(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__meshopt_mesh_remove_levels(double mesh, double from_level)
{
    auto&& __result = meshopt_mesh_remove_levels(static_cast<double>(mesh), static_cast<double>(from_level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: vertices, type: Buffer
    gm::wire::GMBuffer vertices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: layout, type: Float64[]
    std::vector<double> layout = gm::wire::codec::readVector<double>(__br);

    // field: strip, type: Bool
    bool strip = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __meshopt_mesh_create(vertices, offset, count, layout, strip);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_create_indexed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: vertices, type: Buffer
    gm::wire::GMBuffer vertices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: layout, type: Float64[]
    std::vector<double> layout = gm::wire::codec::readVector<double>(__br);

    // field: indices, type: Buffer
    gm::wire::GMBuffer indices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: index_offset, type: Float64
    double index_offset = gm::wire::codec::readValue<double>(__br);

    // field: index_count, type: Float64
    double index_count = gm::wire::codec::readValue<double>(__br);

    // field: index_type, type: Float64
    double index_type = gm::wire::codec::readValue<double>(__br);

    // field: strip, type: Bool
    bool strip = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __meshopt_mesh_create_indexed(vertices, offset, count, layout, indices, index_offset, index_count, index_type, strip);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_optimize(double mesh, double what, double overdraw_threshold)
{
    auto&& __result = __meshopt_mesh_optimize(static_cast<double>(mesh), static_cast<double>(what), static_cast<double>(overdraw_threshold));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_add_level(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: mesh, type: Float64
    double mesh = gm::wire::codec::readValue<double>(__br);

    // field: from_level, type: Float64
    double from_level = gm::wire::codec::readValue<double>(__br);

    // field: triangles, type: Float64
    double triangles = gm::wire::codec::readValue<double>(__br);

    // field: error, type: Float64
    double error = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Float64
    double flags = gm::wire::codec::readValue<double>(__br);

    // field: weights, type: Float64[]
    std::vector<double> weights = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __meshopt_mesh_add_level(mesh, from_level, triangles, error, flags, weights);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_build_levels(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: mesh, type: Float64
    double mesh = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: ratio, type: Float64
    double ratio = gm::wire::codec::readValue<double>(__br);

    // field: error, type: Float64
    double error = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Float64
    double flags = gm::wire::codec::readValue<double>(__br);

    // field: weights, type: Float64[]
    std::vector<double> weights = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __meshopt_mesh_build_levels(mesh, count, ratio, error, flags, weights);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_build_levels_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: mesh, type: Float64
    double mesh = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: ratio, type: Float64
    double ratio = gm::wire::codec::readValue<double>(__br);

    // field: error, type: Float64
    double error = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Float64
    double flags = gm::wire::codec::readValue<double>(__br);

    // field: weights, type: Float64[]
    std::vector<double> weights = gm::wire::codec::readVector<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = __meshopt_mesh_build_levels_async(mesh, count, ratio, error, flags, weights, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_quantize(double mesh, double position_bits, double normal_bits, double texcoord_bits, double other_bits)
{
    auto&& __result = __meshopt_mesh_quantize(static_cast<double>(mesh), static_cast<double>(position_bits), static_cast<double>(normal_bits), static_cast<double>(texcoord_bits), static_cast<double>(other_bits));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_pack(double mesh)
{
    auto&& __result = __meshopt_mesh_pack(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_layout(double mesh, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = __meshopt_mesh_layout(static_cast<double>(mesh));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: Float64[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____meshopt_hold_output(double mesh, double level, double output)
{
    auto&& __result = __meshopt_hold_output(static_cast<double>(mesh), static_cast<double>(level), static_cast<double>(output));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_hold_file(double mesh)
{
    auto&& __result = __meshopt_hold_file(static_cast<double>(mesh));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_hold_encoded(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: codec, type: Float64
    double codec = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __meshopt_hold_encoded(buffer, offset, codec, count, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_hold_decoded(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: bytes, type: Float64
    double bytes = gm::wire::codec::readValue<double>(__br);

    // field: codec, type: Float64
    double codec = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: filter, type: Float64
    double filter = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __meshopt_hold_decoded(buffer, offset, bytes, codec, count, size, filter);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_held_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __meshopt_held_read(destination, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____meshopt_mesh_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __meshopt_mesh_load(buffer, offset, size);
    return static_cast<double>(__result);
}

