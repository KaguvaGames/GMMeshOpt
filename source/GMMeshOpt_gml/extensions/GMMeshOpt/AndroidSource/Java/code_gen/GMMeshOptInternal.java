package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMMeshOptBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMMeshOptInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMMeshOpt_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMMeshOpt_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMMeshOpt_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMMeshOpt_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__meshopt_get_version()
    {
        return __EXT_JNI__meshopt_get_version();
    }
    public String __EXT_NATIVE__meshopt_library_version()
    {
        return __EXT_JNI__meshopt_library_version();
    }
    public double __EXT_NATIVE__meshopt_is_ready()
    {
        return __EXT_JNI__meshopt_is_ready();
    }
    public double __EXT_NATIVE__meshopt_last_error_code()
    {
        return __EXT_JNI__meshopt_last_error_code();
    }
    public String __EXT_NATIVE__meshopt_last_error()
    {
        return __EXT_JNI__meshopt_last_error();
    }
    public double __EXT_NATIVE__meshopt_get_mesh_count()
    {
        return __EXT_JNI__meshopt_get_mesh_count();
    }
    public double __EXT_NATIVE__meshopt_shutdown()
    {
        return __EXT_JNI__meshopt_shutdown();
    }
    public double __EXT_NATIVE__meshopt_mesh_exists(double mesh)
    {
        return __EXT_JNI__meshopt_mesh_exists(mesh);
    }
    public double __EXT_NATIVE__meshopt_mesh_destroy(double mesh)
    {
        return __EXT_JNI__meshopt_mesh_destroy(mesh);
    }
    public double __EXT_NATIVE__meshopt_mesh_copy(double mesh)
    {
        return __EXT_JNI__meshopt_mesh_copy(mesh);
    }
    public double __EXT_NATIVE__meshopt_mesh_get_info(double mesh, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__meshopt_mesh_get_info(mesh, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__meshopt_mesh_get_level(double mesh, double level, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__meshopt_mesh_get_level(mesh, level, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__meshopt_mesh_get_stats(double mesh, double level, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__meshopt_mesh_get_stats(mesh, level, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__meshopt_mesh_level_count(double mesh)
    {
        return __EXT_JNI__meshopt_mesh_level_count(mesh);
    }
    public double __EXT_NATIVE__meshopt_mesh_remove_levels(double mesh, double from_level)
    {
        return __EXT_JNI__meshopt_mesh_remove_levels(mesh, from_level);
    }
    public double __EXT_NATIVE____meshopt_mesh_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_mesh_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_mesh_create_indexed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_mesh_create_indexed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_mesh_optimize(double mesh, double what, double overdraw_threshold)
    {
        return __EXT_JNI____meshopt_mesh_optimize(mesh, what, overdraw_threshold);
    }
    public double __EXT_NATIVE____meshopt_mesh_add_level(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_mesh_add_level(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_mesh_build_levels(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_mesh_build_levels(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_mesh_build_levels_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_mesh_build_levels_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_mesh_quantize(double mesh, double position_bits, double normal_bits, double texcoord_bits, double other_bits)
    {
        return __EXT_JNI____meshopt_mesh_quantize(mesh, position_bits, normal_bits, texcoord_bits, other_bits);
    }
    public double __EXT_NATIVE____meshopt_mesh_pack(double mesh)
    {
        return __EXT_JNI____meshopt_mesh_pack(mesh);
    }
    public double __EXT_NATIVE____meshopt_mesh_layout(double mesh, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI____meshopt_mesh_layout(mesh, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_hold_output(double mesh, double level, double output)
    {
        return __EXT_JNI____meshopt_hold_output(mesh, level, output);
    }
    public double __EXT_NATIVE____meshopt_hold_file(double mesh)
    {
        return __EXT_JNI____meshopt_hold_file(mesh);
    }
    public double __EXT_NATIVE____meshopt_hold_encoded(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_hold_encoded(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_hold_decoded(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_hold_decoded(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_held_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_held_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____meshopt_mesh_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____meshopt_mesh_load(__arg_buffer, __arg_buffer_length);
    }
}