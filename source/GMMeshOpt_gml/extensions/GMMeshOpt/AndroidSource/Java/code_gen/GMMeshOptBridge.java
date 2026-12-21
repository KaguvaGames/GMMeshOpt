package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMMeshOptBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMMeshOpt");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMMeshOpt_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMMeshOpt_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__meshopt_get_version();
    public static native String __EXT_JNI__meshopt_library_version();
    public static native double __EXT_JNI__meshopt_is_ready();
    public static native double __EXT_JNI__meshopt_last_error_code();
    public static native String __EXT_JNI__meshopt_last_error();
    public static native double __EXT_JNI__meshopt_get_mesh_count();
    public static native double __EXT_JNI__meshopt_shutdown();
    public static native double __EXT_JNI__meshopt_mesh_exists(double mesh);
    public static native double __EXT_JNI__meshopt_mesh_destroy(double mesh);
    public static native double __EXT_JNI__meshopt_mesh_copy(double mesh);
    public static native double __EXT_JNI__meshopt_mesh_get_info(double mesh, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__meshopt_mesh_get_level(double mesh, double level, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__meshopt_mesh_get_stats(double mesh, double level, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__meshopt_mesh_level_count(double mesh);
    public static native double __EXT_JNI__meshopt_mesh_remove_levels(double mesh, double from_level);
    public static native double __EXT_JNI____meshopt_mesh_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____meshopt_mesh_create_indexed(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____meshopt_mesh_optimize(double mesh, double what, double overdraw_threshold);
    public static native double __EXT_JNI____meshopt_mesh_add_level(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____meshopt_mesh_build_levels(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____meshopt_mesh_build_levels_async(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____meshopt_mesh_quantize(double mesh, double position_bits, double normal_bits, double texcoord_bits, double other_bits);
    public static native double __EXT_JNI____meshopt_mesh_pack(double mesh);
    public static native double __EXT_JNI____meshopt_mesh_layout(double mesh, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____meshopt_hold_output(double mesh, double level, double output);
    public static native double __EXT_JNI____meshopt_hold_file(double mesh);
    public static native double __EXT_JNI____meshopt_hold_encoded(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____meshopt_hold_decoded(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____meshopt_held_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____meshopt_mesh_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
}