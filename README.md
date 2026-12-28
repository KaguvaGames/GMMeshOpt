# GMMeshOpt

[meshoptimizer](https://github.com/zeux/meshoptimizer) for GameMaker: fewer triangles for things that are far away, half the vertices for the same picture, and small model files. Every function starts with `meshopt_`.

![An army of helmets at sunset, each with the detail that its distance allows](docs/pictures/army.jpg)

The demo's first page: 1,600 helmets of 23,358 triangles. Here 8.1 million triangles are drawn instead of 36.3 million, and nobody can tell. It is a heavy page all the same: with levels on and about 6 million triangles it ran at 18 frames per second on a Mac mini (M1). Start the demo with `GMMESHOPT_SHOW=1` to save that page as pictures; the metal, the sky and the wet floor are its own shaders.

- **Detail levels:** a chain of simpler versions of a model, all in one vertex buffer, and a helper that picks one by its distance.
- **Triangle strips:** GameMaker has no index buffers, so every triangle brings three vertices. A strip needs about half as many.
- **Packed vertices:** 12 bytes for position, normal and texture coordinate instead of 32.
- **Small files:** a sixth of the size or less, with a checksum, for every platform.
- **Your own formats:** it works on GameMaker's buffers, vertex buffers and vertex formats, with colours, bones and weights.
- **Also meshoptimizer's other parts:** vertex cache, overdraw and fetch order, statistics, and its formats for vertices and indices, as in glTF files with `EXT_meshopt_compression`.

```gml
// Create: a buffer or vertex buffer of triangles in your own vertex format
var _mesh = meshopt_mesh_create_from_vertex_buffer(vertex_buffer, format);
meshopt_mesh_build_levels(_mesh, 4);          // each with half the triangles
meshopt_mesh_optimize(_mesh);
model = new MeshoptModel(_mesh);              // all levels in one vertex buffer
meshopt_mesh_destroy(_mesh);
focal = meshopt_focal(720, 60);               // height of the view, field of view
level = 0;

// Draw: with your own shader, as before
var _distance = point_distance_3d(camera_x, camera_y, camera_z, x, y, z);
level = model.pick(_distance, focal, 1, level); // the coarsest level that is wrong by less than a pixel
model.submit(texture, level);
```

![Detail levels side by side](docs/pictures/levels.png)

[The guide](docs/GUIDE.md) explains every function. [Notes for developers](docs/HANDOFF.md) say how it is built and tested.

## When to use it

**A good choice for:**

- 3D worlds with many detailed models far away: simpler versions made our test field 2.3 to 2.8 times as fast on computers.
- Less memory for the same picture: triangle strips need about half, with the same shader.
- Small model files: the helmet in our demo went from 2.24 MB to 0.38 MB.

**Better with something else:**

- Games with a few low-poly models: they draw fast already, so plain vertex buffers with vertex_freeze are enough.
- Games slowed by too many vertex_submit calls or a heavy shader: this gains nothing there, so join models or simplify the shader.
- One or two models that need a simpler version: the Decimate modifier in Blender does it by hand, with no extension.

## What each step really gains in GameMaker

meshoptimizer is made for engines with index buffers. `vertex_submit` has none, so some of its famous steps do nothing here. We measured them.

| Step | Memory | Speed | Worth it? |
|---|---|---|---|
| Detail levels | a little more: all levels together take about twice the full mesh | the largest gain when many models are far away: 2.3 to 2.8 times as fast in our field | yes |
| Strips | about half | 30 to 45 % less time when vertices are the limit | yes: free, same picture, same shader |
| Packed vertices | about a third | a little faster or slower | for memory and loading; needs a changed shader |
| Vertex cache, overdraw and fetch order | none | none by itself | only as preparation: strips and files get smaller |
| Files | | faster to download | yes |

It gains nothing when your game waits for something else: too many separate `vertex_submit` calls, large areas with a costly shader, or GML code. Levels make triangles fewer, not calls.

### Size

The helmet of the demo: 23,358 triangles, 70,074 vertices of 32 bytes, of which 14,085 are different.

| In the graphics card's memory | | |
|---|---:|---:|
| Triangles as they are | 2.24 MB | 100 % |
| As a strip | 1.20 MB | 54 % |
| Packed vertices | 840.9 KB | 38 % |
| Packed, as a strip | 450.5 KB | 20 % |

| As a file, only the full mesh | | |
|---|---:|---:|
| `buffer_save` | 2.24 MB | 100 % |
| `buffer_compress` | 682.7 KB | 30 % |
| `meshopt_mesh_save` | 378.4 KB | 17 % |
| Rounded (`meshopt_mesh_quantize`) and saved | 199.2 KB | 9 % |
| Packed and saved | 166.7 KB | 7 % |

### Frame time

100 helmets, one `vertex_submit` each, middle value of 60 rounds in milliseconds. The time is that of the whole step, until the graphics card is done.

| 100 small helmets, 2.3 million triangles | Windows PC,<br>Intel HD 630 | Mac mini,<br>Apple M1 | Edge on the PC,<br>Intel HD 630 |
|---|---:|---:|---:|
| Nothing (the clock itself) | 0.9 | 0.4 | 1.6 |
| Triangles in the file's order | 10.8 | 5.2 | 14.8 |
| The same, in the best order | 10.7 | 5.6 | 14.8 |
| As a strip | 6.4 | 3.6 | 8.3 |
| Packed, as a list | 10.0 | 6.1 | 13.2 |
| Packed, as a strip | 6.1 | 3.6 | 7.9 |
| Level 1 (half the triangles), as a strip | 4.2 | 2.5 | 5.2 |
| Level 2, as a strip | 3.1 | 1.6 | 3.7 |
| Level 3, as a strip | 2.5 | 1.1 | 2.9 |
| Level 4, as a strip | 2.4 | 0.9 | 2.5 |

|  | Windows PC,<br>Intel HD 630 | Mac mini,<br>Apple M1 | Edge on the PC,<br>Intel HD 630 |
|---|---:|---:|---:|
| Large, in the file's order | 13.4 | 2.6 | 14.2 |
| Large, in cache order | 14.3 | 2.5 | 13.8 |
| Large, in overdraw order too | 13.7 | 2.5 | 13.5 |
| 576 helmets near and far, all in full detail | 30.6 | 16.7 | 41.1 |
| The same, each with the level its distance allows | 11.1 | 7.4 | 14.8 |

"Large" is one helmet as large as the screen, from 6 sides, with much work for each pixel. That is where the overdraw order should help. It changed 5 % or less, up on one and down on the others, which is about as much as the rounds differ.

- **Strips** saved 30 to 45 % of the time here, where vertices are the limit.
- **Detail levels** made the field 2.3 to 2.8 times as fast. They draw 3.7 instead of 13.5 million triangles there.
- **Packed vertices** changed little: 11 % faster to 18 % slower as a list, about the same as a strip. In a browser that draws without a graphics card (software rendering), they were 10 times as slow.
- **The order alone** gained nothing in a list.

The PC is a laptop from 2017 (i7-7700HQ) and did nothing else of ours meanwhile. The Mac may have had other work. Compare inside one column. No dedicated graphics card was measured.

The real phones ran only the short version inside the self-test (100 helmets, 3 rounds), so their numbers are rough: on the iPhone 13 a strip took 7.0 instead of 8.2 ms and the field with levels 23.9 instead of 50.7 ms; on the Pixel 9 a strip took 8.0 instead of 10.4 ms and the field 21.6 instead of 39.1 ms. Strips and levels help there too, and the order alone gained nothing.

`GMMESHOPT_SPEED=1` runs the same on your own device, and so does the page "Speed" of the demo.

### Making levels

Six levels of the helmet took 133 to 139 ms on this PC, putting all of them in order 13 to 15 ms.

Do it in a tool or once at the start, save the mesh, and load it later. `meshopt_mesh_build_levels_async` does it while the game goes on.

## Results of the tests

The demo tests itself: every function, many vertex formats, wrong arguments, damaged files, levels made in the background, and drawn pictures compared pixel by pixel. Triangles, levels and files have the same checksums on every platform.

| Platform | Checks passed | Failed | Where |
|---|---:|---:|---|
| Windows x64 | 370 | 0 | a real PC |
| macOS arm64 | 370 | 0 | a real Mac |
| Linux x64 | 370 | 0 | Ubuntu in a virtual machine |
| Android arm64 | 370 | 0 | the emulator |
| Android arm64 | 370 | 0 | a real Pixel 9 (Android 17) |
| iOS | 370 | 0 | the simulator |
| iOS | 370 | 0 | a real iPhone 13 |
| HTML5 | 370 | 0 | Edge without a window |

- **The C++ alone:** 4,705 checks on Linux, with 3,000 damaged files, and 877 more with the address and undefined behaviour sanitizers.
- **With GMglTF and GMRender3D:** a project with all three made levels of an avocado (682 to 42 triangles) and of a skinned fox, and drew the avocado and the helmet with GMRender3D. Tried on macOS only. The fox has 576 triangles with flat shading and got only one more level, 288.

**Never tried:** tablets and phones other than the iPhone 13 and the Pixel 9, an Intel Mac, 32-bit and x86 Android, Firefox, Safari and Chrome, dedicated graphics cards, games compiled with YYC, and the examples for GMglTF and GMRender3D on anything but macOS.

## Install

Copy these into your project: the extensions `GMMeshOpt` and `ExtensionCore`, and the scripts `GMMeshOpt_API`, `GMMeshOpt_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`. GameMaker 2024.14.

With the game, give the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).

It adds to a game:

| | |
|---|---|
| Windows | 0.22 MB |
| macOS (Intel and Apple) | 0.66 MB |
| Linux | 0.36 MB |
| Android, for each kind of processor | 0.68 to 0.99 MB |
| HTML5 | 0.10 MB, 0.07 MB as it is sent (gzip) |

For models from [GMglTF](examples/meshopt_gltf.gml) and for [GMRender3D](examples/meshopt_render3d.gml), copy the script from `examples` too.

## Limits

- Levels need triangles that share vertices. Models with flat shading share none: they need `MeshoptSimplify.Permissive`, and their strips are larger than lists, so `MeshoptModel` draws them as lists. [More in the guide](docs/GUIDE.md#detail-levels).
- Seams of texture coordinates stay. A model whose texture is in very many small pieces stops early.
- The error of a level is an estimate, and the picture can differ more than that where light and shadow change. Look at it.
- Levels switch at once, they don't fade.
- Strips don't suit shaders that count vertices in threes.
- A packed mesh can't be simplified, and drawing it needs [its own vertex shader](docs/GUIDE.md#packed-vertices).
- After loading a file, a triangle may start at another of its corners.
- A vertex has at most 256 bytes.
- HTML5: `meshopt_mesh_build_levels_async` does its work at once, so the game stops for that time.
- Not included from meshoptimizer: meshlets, and simplifying point clouds. GameMaker can't draw meshlets.

## Other extensions

YoYo Games has nothing like it, and we found no GameMaker extension that simplifies meshes. We looked in December 2026 at YoYo's repositories on GitHub and in two web searches, so one may exist. Nearby:

- [gamemaker-3d-io](https://github.com/massivecatapult/gamemaker-3d-io) and [blender-gms-vtx-buffer](https://github.com/blender-to-gmstudio/blender-gms-vtx-buffer) export vertex buffers from Blender. There, the Decimate modifier makes simpler models by hand.
- dotobj and Penguin by others load models.

## Demo

[source/GMMeshOpt_gml/GMMeshOpt.yyp](source/GMMeshOpt_gml/GMMeshOpt.yyp)

| | |
|---|---|
| ![A level for every distance](docs/pictures/field.png) | ![What each step saves](docs/pictures/size.png) |
| ![Measured speed](docs/pictures/speed.png) | ![Self-test](docs/pictures/tests.png) |

The helmet is "Sci-Fi Helmet" by Michael Pavlovic, CC0.

## Support

GMMeshOpt is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE). meshoptimizer is used under its MIT licence: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt). Its author has nothing to do with GMMeshOpt and doesn't recommend it.
