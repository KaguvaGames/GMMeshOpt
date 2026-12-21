// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class MeshoptError : std::int32_t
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
    };

    enum class MeshoptAttribute : std::int32_t
    {
        Position = 0,
        Normal = 1,
        Colour = 2,
        Texcoord = 3,
        Other = 4
    };

    enum class MeshoptType : std::int32_t
    {
        Float1 = 1,
        Float2 = 2,
        Float3 = 3,
        Float4 = 4,
        Bytes4 = 5
    };

    enum class MeshoptOptimize : std::int32_t
    {
        Cache = 1,
        Overdraw = 2,
        Fetch = 4,
        All = 7
    };

    enum class MeshoptSimplify : std::int32_t
    {
        None = 0,
        LockBorder = 1,
        Prune = 2,
        Regular = 4,
        Permissive = 8,
        Sloppy = 16
    };

    enum class MeshoptOutput : std::int32_t
    {
        List = 0,
        Strip = 1,
        Lines = 2,
        Vertices = 3,
        Indices16 = 4,
        Indices32 = 5
    };

    enum class MeshoptIndex : std::int32_t
    {
        U16 = 2,
        U32 = 4
    };

    enum class MeshoptCodec : std::int32_t
    {
        Vertices = 0,
        Triangles = 1,
        Indices = 2
    };

    enum class MeshoptFilter : std::int32_t
    {
        None = 0,
        Octahedral = 1,
        Quaternion = 2,
        Exponential = 3
    };

}


namespace gm_structs
{
    struct MeshoptInfo;
    struct MeshoptLevel;
    struct MeshoptStats;

    struct MeshoptInfo
    {
        double vertices;
        double stride;
        double levels;
        double triangles;
        double source_vertices;
        double dropped;
        bool busy;
        bool packed;
        std::vector<double> bounds;
        std::vector<double> unpack;
    };

    struct MeshoptLevel
    {
        double triangles;
        double vertices;
        double error;
    };

    struct MeshoptStats
    {
        double triangles;
        double vertices;
        double list_vertices;
        double strip_vertices;
        double list_bytes;
        double strip_bytes;
        double indexed_bytes;
        double transforms_per_triangle;
        double transforms_per_vertex;
        double overdraw;
        double overfetch;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::MeshoptInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::MeshoptInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.vertices);
        gm::wire::codec::writeValue(_buf, obj.stride);
        gm::wire::codec::writeValue(_buf, obj.levels);
        gm::wire::codec::writeValue(_buf, obj.triangles);
        gm::wire::codec::writeValue(_buf, obj.source_vertices);
        gm::wire::codec::writeValue(_buf, obj.dropped);
        gm::wire::codec::writeValue(_buf, obj.busy);
        gm::wire::codec::writeValue(_buf, obj.packed);
        gm::wire::codec::writeValue(_buf, obj.bounds);
        gm::wire::codec::writeValue(_buf, obj.unpack);
    }

    template<>
    inline gm_structs::MeshoptInfo readValue<gm_structs::MeshoptInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MeshoptInfo obj;
        obj.vertices = gm::wire::codec::readValue<double>(_buf);
        obj.stride = gm::wire::codec::readValue<double>(_buf);
        obj.levels = gm::wire::codec::readValue<double>(_buf);
        obj.triangles = gm::wire::codec::readValue<double>(_buf);
        obj.source_vertices = gm::wire::codec::readValue<double>(_buf);
        obj.dropped = gm::wire::codec::readValue<double>(_buf);
        obj.busy = gm::wire::codec::readValue<bool>(_buf);
        obj.packed = gm::wire::codec::readValue<bool>(_buf);
        obj.bounds = gm::wire::codec::readVector<double>(_buf);
        obj.unpack = gm::wire::codec::readVector<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MeshoptLevel>(gm::byteio::IByteWriter& _buf, const gm_structs::MeshoptLevel& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.triangles);
        gm::wire::codec::writeValue(_buf, obj.vertices);
        gm::wire::codec::writeValue(_buf, obj.error);
    }

    template<>
    inline gm_structs::MeshoptLevel readValue<gm_structs::MeshoptLevel>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MeshoptLevel obj;
        obj.triangles = gm::wire::codec::readValue<double>(_buf);
        obj.vertices = gm::wire::codec::readValue<double>(_buf);
        obj.error = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::MeshoptStats>(gm::byteio::IByteWriter& _buf, const gm_structs::MeshoptStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.triangles);
        gm::wire::codec::writeValue(_buf, obj.vertices);
        gm::wire::codec::writeValue(_buf, obj.list_vertices);
        gm::wire::codec::writeValue(_buf, obj.strip_vertices);
        gm::wire::codec::writeValue(_buf, obj.list_bytes);
        gm::wire::codec::writeValue(_buf, obj.strip_bytes);
        gm::wire::codec::writeValue(_buf, obj.indexed_bytes);
        gm::wire::codec::writeValue(_buf, obj.transforms_per_triangle);
        gm::wire::codec::writeValue(_buf, obj.transforms_per_vertex);
        gm::wire::codec::writeValue(_buf, obj.overdraw);
        gm::wire::codec::writeValue(_buf, obj.overfetch);
    }

    template<>
    inline gm_structs::MeshoptStats readValue<gm_structs::MeshoptStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::MeshoptStats obj;
        obj.triangles = gm::wire::codec::readValue<double>(_buf);
        obj.vertices = gm::wire::codec::readValue<double>(_buf);
        obj.list_vertices = gm::wire::codec::readValue<double>(_buf);
        obj.strip_vertices = gm::wire::codec::readValue<double>(_buf);
        obj.list_bytes = gm::wire::codec::readValue<double>(_buf);
        obj.strip_bytes = gm::wire::codec::readValue<double>(_buf);
        obj.indexed_bytes = gm::wire::codec::readValue<double>(_buf);
        obj.transforms_per_triangle = gm::wire::codec::readValue<double>(_buf);
        obj.transforms_per_vertex = gm::wire::codec::readValue<double>(_buf);
        obj.overdraw = gm::wire::codec::readValue<double>(_buf);
        obj.overfetch = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::MeshoptInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::MeshoptLevel>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::MeshoptStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

}

std::string meshopt_get_version();
std::string meshopt_library_version();
bool meshopt_is_ready();
std::int32_t meshopt_last_error_code();
std::string meshopt_last_error();
std::int32_t meshopt_get_mesh_count();
void meshopt_shutdown();
bool meshopt_mesh_exists(double mesh);
std::int32_t meshopt_mesh_destroy(double mesh);
double meshopt_mesh_copy(double mesh);
std::optional<gm_structs::MeshoptInfo> meshopt_mesh_get_info(double mesh);
std::optional<gm_structs::MeshoptLevel> meshopt_mesh_get_level(double mesh, double level);
std::optional<gm_structs::MeshoptStats> meshopt_mesh_get_stats(double mesh, double level);
std::int32_t meshopt_mesh_level_count(double mesh);
std::int32_t meshopt_mesh_remove_levels(double mesh, double from_level);
double __meshopt_mesh_create(gm::wire::GMBuffer vertices, double offset, double count, const std::vector<double>& layout, bool strip);
double __meshopt_mesh_create_indexed(gm::wire::GMBuffer vertices, double offset, double count, const std::vector<double>& layout, gm::wire::GMBuffer indices, double index_offset, double index_count, double index_type, bool strip);
std::int32_t __meshopt_mesh_optimize(double mesh, double what, double overdraw_threshold);
std::int32_t __meshopt_mesh_add_level(double mesh, double from_level, double triangles, double error, double flags, const std::vector<double>& weights);
std::int32_t __meshopt_mesh_build_levels(double mesh, double count, double ratio, double error, double flags, const std::vector<double>& weights);
std::int32_t __meshopt_mesh_build_levels_async(double mesh, double count, double ratio, double error, double flags, const std::vector<double>& weights, const gm::wire::GMFunction& callback);
std::int32_t __meshopt_mesh_quantize(double mesh, double position_bits, double normal_bits, double texcoord_bits, double other_bits);
double __meshopt_mesh_pack(double mesh);
std::vector<double> __meshopt_mesh_layout(double mesh);
double __meshopt_hold_output(double mesh, double level, double output);
double __meshopt_hold_file(double mesh);
double __meshopt_hold_encoded(gm::wire::GMBuffer buffer, double offset, double codec, double count, double size);
double __meshopt_hold_decoded(gm::wire::GMBuffer buffer, double offset, double bytes, double codec, double count, double size, double filter);
std::int32_t __meshopt_held_read(gm::wire::GMBuffer destination, double offset);
double __meshopt_mesh_load(gm::wire::GMBuffer buffer, double offset, double size);
