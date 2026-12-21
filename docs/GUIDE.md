# GMMeshOpt guide

- [Meshes](#meshes)
- [Detail levels](#detail-levels)
- [Drawing](#drawing)
- [Order and strips](#order-and-strips)
- [Packed vertices](#packed-vertices)
- [Files](#files)
- [In the background](#in-the-background)
- [With other extensions](#with-other-extensions)
- [Errors](#errors)
- [All functions](#all-functions)

## Meshes

A mesh is a number. It holds each different vertex once, and one or more levels: lists of triangles over those vertices. Level 0 is the full mesh.

```gml
var _mesh = meshopt_mesh_create(buffer, format);
if (_mesh < 0) show_debug_message(meshopt_last_error());
...
meshopt_mesh_destroy(_mesh);
```

`buffer` has triangles as `vertex_submit` draws them, 3 vertices for each. `format` is the vertex format. Two vertices are the same when all their bytes are.

| What you have | What to call |
|---|---|
| a buffer of triangles or a strip | `meshopt_mesh_create(buffer, format, [offset], [vertex_count], [primitive])` |
| a vertex buffer | `meshopt_mesh_create_from_vertex_buffer(vertex_buffer, format)`, before `vertex_freeze` |
| vertices and indices | `meshopt_mesh_create_indexed(...)` |
| a file of this extension | `meshopt_mesh_load_file(file_name)` |

### What it knows about your vertices

From the format it takes the first position, the first normal, the first colour and all texture coordinates (`vertex_type_float2`). All else, such as bones, weights and tangents, is copied without a look at it. A vertex has at most 256 bytes.

For bytes that have no vertex format, describe them yourself:

```gml
var _layout = meshopt_layout_create([
    [MeshoptAttribute.Position, MeshoptType.Float3],
    [MeshoptAttribute.Normal, MeshoptType.Float3],
    [MeshoptAttribute.Other, MeshoptType.Float4]]);
```

## Detail levels

```gml
meshopt_mesh_build_levels(_mesh, 4);          // up to 4, each with half the triangles of the one before
meshopt_mesh_build_levels(_mesh, 6, 0.6);     // up to 6, each with 60 %
```

It returns how many were made. The chain ends early when a mesh can't be made much simpler.

For a single level: `meshopt_mesh_simplify(_mesh, 500)` aims at 500 triangles, and `meshopt_mesh_simplify(_mesh, 0, { error: 0.01 })` goes as far as an error of 0.01 allows.

The options, all optional:

| | Default | |
|---|---|---|
| `error` | -1 | about how far the surface may move, in units of the model. -1 = any |
| `normal` | 0.5 | how much a change of normals counts. Higher keeps creases and light, lower keeps the outline |
| `colour` | 0.5 | the same for vertex colours |
| `texcoord` | 0 | the same for texture coordinates. Try 0.5 when a texture swims |
| `flags` | `Prune` | `MeshoptSimplify` values, added together |
| `from_level` | 0 | only for `meshopt_mesh_simplify` |

| Flag | For |
|---|---|
| `LockBorder` | terrain tiles and other parts that must fit together: open edges stay |
| `Prune` | small loose parts go when they no longer matter |
| `Regular` | skinned models: triangles of even size bend better |
| `Permissive` | flat shading and many hard edges |
| `Sloppy` | the last resort: ignores connections and looks rough, but reaches any number |

**Too few levels?** Triangles hang together only where they share vertices. A model with flat shading has a normal for each triangle, so nothing is shared and nothing can be simplified. `MeshoptSimplify.Prune + MeshoptSimplify.Permissive` lets it cross hard edges. A texture with very many small pieces sets limits too: seams must stay.

`meshopt_mesh_get_level(mesh, level)` tells triangles, vertices and `error`. The error is an estimate, not a promise.

## Drawing

```gml
// Create
meshopt_mesh_optimize(_mesh);
model = new MeshoptModel(_mesh);              // all levels in one vertex buffer
meshopt_mesh_destroy(_mesh);
level = 0;
focal = meshopt_focal(720, 60);               // height of the view in pixels, vertical field of view

// Draw
var _d = point_distance_3d(camera_x, camera_y, camera_z, x, y, z) / scale;
level = model.pick(_d, focal, 1, level);      // the error may be 1 pixel large
matrix_set(matrix_world, matrix_build(x, y, z, 0, 0, direction, scale, scale, scale));
model.submit(texture, level);

// Clean Up
model.destroy();
```

Your shader and your vertex format stay as they are. Pass your format as the second argument if the shader needs its exact attributes; otherwise the model gets an equal one.

`pick` takes the coarsest level whose error is smaller than so many pixels. The last argument is the level of the last frame: a level is left a little later than it is taken, so a model at the limit doesn't flicker between two. Change `1` to 2 or 4 to go coarser. If you prefer fixed distances, skip `pick` and give `submit` the level.

The vertex buffer has an `x`, `y`, `z` and `radius` of a ball around the model, `levels` with `first` and `count` for your own `vertex_submit_ext`, `primitive`, and `bytes`.

## Order and strips

GameMaker has no index buffers: in a list, every triangle brings its own three vertices, and each is worked out again. So the famous orders of meshoptimizer don't gain anything by themselves in `vertex_submit`. They do two things here: files get smaller, and strips get good.

A **strip** (`pr_trianglestrip`) shares two vertices between neighbours. Separate pieces are joined by triangles without a surface, which the graphics card throws away. It is the same picture. `MeshoptModel` takes strips by itself when they are smaller. For models with flat shading they are larger, and it takes a list.

Two things don't work with strips: barycentric tricks and other shaders that count vertices in threes, and changing single triangles later.

`meshopt_mesh_optimize` comes last, after the levels. `meshopt_mesh_get_stats` measures a level: sizes, how often vertices would be worked out with an index buffer, and overdraw.

## Packed vertices

```gml
var _packed = meshopt_mesh_pack(_mesh);       // after the levels
model = new MeshoptModel(_packed);
```

Position, normal and texture coordinate take 12 bytes instead of 32. Positions have 65536 steps along the largest side of the model, normals are 8-bit octahedral, texture coordinates have 16 bits each. Colours, bones and weights stay as they are.

Every attribute of 4 bytes is read as a colour, so the vertex shader must unpack them:

```glsl
attribute vec4 in_Colour0; // x, y
attribute vec4 in_Colour1; // z, normal
attribute vec4 in_Colour2; // texture coordinate; then the other attributes in their order

uniform vec4 u_unpack;     // x, y, z, scale
uniform vec4 u_unpack_uv;  // u, v, u scale, v scale

float word(vec2 c) { return (floor(c.x * 255.0 + 0.5) + floor(c.y * 255.0 + 0.5) * 256.0) / 65535.0; }

vec3 unpack_normal(vec2 c)
{
    vec2 p = c * (255.0 / 127.0) - 1.0;
    vec3 n = vec3(p, 1.0 - abs(p.x) - abs(p.y));
    float t = max(-n.z, 0.0);
    n.x += n.x >= 0.0 ? -t : t;
    n.y += n.y >= 0.0 ? -t : t;
    return normalize(n);
}

void main()
{
    vec3 position = vec3(word(in_Colour0.rg), word(in_Colour0.ba), word(in_Colour1.rg)) * u_unpack.w + u_unpack.xyz;
    vec3 normal = unpack_normal(in_Colour1.ba);
    vec2 uv = vec2(word(in_Colour2.rg), word(in_Colour2.ba)) * u_unpack_uv.zw + u_unpack_uv.xy;
    ...
}
```

```gml
var _u = model.unpack;
shader_set_uniform_f(u_unpack, _u[0], _u[1], _u[2], _u[3]);
shader_set_uniform_f(u_unpack_uv, _u[4], _u[5], _u[6], _u[7]);
```

The demo has it as `sh_mo_packed`. Packing saves memory and loading time. It hardly changed the drawing speed on the computers we measured, and it is very slow in browsers without a graphics card. A packed mesh can be saved, put in order and drawn, but not simplified.

**Without a new shader:** `meshopt_mesh_quantize(_mesh)` rounds the numbers and keeps the format. The vertex buffer stays as large, but the file gets much smaller. 14 bits for positions, 8 for normals and 12 for texture coordinates are the default. A texture coordinate in steps of 1/4096 is right for textures up to 4096 pixels.

## Files

```gml
meshopt_mesh_save_file(_mesh, "rock.gmo");    // all levels, compressed, with a checksum
var _mesh = meshopt_mesh_load_file("rock.gmo");
```

`meshopt_mesh_save` and `meshopt_mesh_load` do the same with buffers. Make levels in a tool or on the first start, save them, and the game only loads. Loading a damaged file gives an error. Every platform reads the files of every other.

A triangle may start at another of its corners after loading. It looks the same.

`meshopt_encode` and `meshopt_decode` are meshoptimizer's bare formats, for your own files, and for glTF files with `EXT_meshopt_compression` (with its filters). Neither has a header or a checksum.

## In the background

```gml
meshopt_mesh_build_levels_async(_mesh, 4, 0.5, {}, function(_mesh, _made, _message)
{
    if (_made < 0) { show_debug_message(_message); return; }
    meshopt_mesh_optimize(_mesh);
    model = new MeshoptModel(_mesh);
    meshopt_mesh_destroy(_mesh);
});
```

Until the callback comes the mesh can be read, but not changed. If you destroy it, the callback comes with an error. In a browser the work is done at once and the callback still comes later, so your code is the same.

## With other extensions

Copy a script from [examples](../examples) into your project:

- **GMglTF**, [meshopt_gltf.gml](../examples/meshopt_gltf.gml): levels for the parts of a glTF, GLB, FBX or OBJ model, skinned ones too.
- **GMRender3D**, [meshopt_render3d.gml](../examples/meshopt_render3d.gml): a mesh for each level. It has index buffers, so the order of the triangles counts there, and no strips are needed.

Any other library with index buffers takes `meshopt_mesh_to_buffer(mesh, 0, MeshoptOutput.Vertices)` and `MeshoptOutput.Indices16` or `Indices32`.

## Errors

Functions that make something return a negative `MeshoptError` when they fail, or `undefined` where a struct is expected. `meshopt_last_error()` says why in words, `meshopt_last_error_code()` as a number. `MeshoptModel` has `error`: `undefined`, or the reason.

`meshopt_get_mesh_count()` finds meshes that were never destroyed.

## All functions

| | |
|---|---|
| `meshopt_mesh_create`, `_create_indexed`, `_create_from_vertex_buffer` | make a mesh |
| `meshopt_mesh_copy`, `_destroy`, `_exists` | |
| `meshopt_mesh_get_info` | vertices, triangles, bounds, and what to give the shader of a packed mesh |
| `meshopt_mesh_get_level`, `_level_count`, `_remove_levels` | levels |
| `meshopt_mesh_get_stats` | what a level costs. Slow: for tools |
| `meshopt_mesh_get_layout`, `_get_format` | its attributes, and a vertex format for them |
| `meshopt_mesh_build_levels`, `_build_levels_async`, `_simplify` | fewer triangles |
| `meshopt_mesh_optimize` | a better order |
| `meshopt_mesh_quantize`, `_pack` | smaller numbers |
| `meshopt_mesh_to_buffer`, `_write`, `_to_vertex_buffer`, `MeshoptModel` | out of the mesh |
| `meshopt_mesh_save`, `_load`, `_save_file`, `_load_file` | files |
| `meshopt_encode`, `_decode` | meshoptimizer's own formats |
| `meshopt_focal`, `meshopt_pick_level` | a level by distance |
| `meshopt_layout_from_format`, `_layout_create` | what vertices look like |
| `meshopt_get_version`, `_library_version`, `_is_ready`, `_get_mesh_count`, `_last_error`, `_last_error_code`, `_shutdown` | general |

Each has its arguments explained above it in the scripts `GMMeshOpt_Tools` and `GMMeshOpt_API`.
