{
  "$GMExtension": "",
  "%Name": "GMMeshOpt",
  "androidactivityinject": null,
  "androidclassname": "GMMeshOpt",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMMeshOpt",
  "copyToTargets": -1,
  "description": "3D meshes made smaller and faster with meshoptimizer: detail levels, strips, packed vertices, small files, statistics",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMMeshOpt.ext",
      "final": "meshopt_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__meshopt_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_library_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__meshopt_library_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_library_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__meshopt_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_get_mesh_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_get_mesh_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_get_mesh_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_mesh_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_mesh_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_mesh_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_mesh_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_mesh_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_mesh_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_mesh_copy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_mesh_copy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_mesh_copy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__meshopt_mesh_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_mesh_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__meshopt_mesh_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__meshopt_mesh_get_level",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} level\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_mesh_get_level",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__meshopt_mesh_get_level",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__meshopt_mesh_get_stats",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} level\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_mesh_get_stats",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__meshopt_mesh_get_stats",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_mesh_level_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_mesh_level_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_mesh_level_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "meshopt_mesh_remove_levels",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} from_level\n@returns {Real}",
          "externalName": "__EXT_NATIVE__meshopt_mesh_remove_levels",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "meshopt_mesh_remove_levels",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_mesh_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_mesh_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_mesh_create_indexed",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_create_indexed",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_mesh_create_indexed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__meshopt_mesh_optimize",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} what\n@param {Real} overdraw_threshold\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_optimize",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__meshopt_mesh_optimize",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_mesh_add_level",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_add_level",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_mesh_add_level",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_mesh_build_levels",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_build_levels",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_mesh_build_levels",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_mesh_build_levels_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_build_levels_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_mesh_build_levels_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__meshopt_mesh_quantize",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} position_bits\n@param {Real} normal_bits\n@param {Real} texcoord_bits\n@param {Real} other_bits\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_quantize",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__meshopt_mesh_quantize",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__meshopt_mesh_pack",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_pack",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__meshopt_mesh_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_mesh_layout",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_layout",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_mesh_layout",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__meshopt_hold_output",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} level\n@param {Real} output\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_hold_output",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__meshopt_hold_output",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__meshopt_hold_file",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} mesh\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_hold_file",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__meshopt_hold_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_hold_encoded",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_hold_encoded",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_hold_encoded",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_hold_decoded",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_hold_decoded",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_hold_decoded",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_held_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_held_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_held_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____meshopt_mesh_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____meshopt_mesh_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____meshopt_mesh_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMMeshOpt_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMMeshOpt_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMMeshOpt_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMMeshOpt_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMMeshOpt_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMMeshOpt_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMMeshOpt.js",
          "name": "GMMeshOpt.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMMeshOpt.dll",
          "name": "GMMeshOpt.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMMeshOpt.dylib",
          "name": "libGMMeshOpt.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMMeshOpt.so",
          "name": "libGMMeshOpt.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMMeshOpt.xcframework",
      "embed": 0,
      "name": "GMMeshOpt.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMMeshOpt",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMMeshOpt",
    "path": "folders/GMMeshOpt.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}