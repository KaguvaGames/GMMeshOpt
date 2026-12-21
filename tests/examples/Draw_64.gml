demo_text(640, 8, "GMglTF: levels of an avocado and of a fox with bones", DEMO_TEXT, 26, fa_center);
var _r = render3d_view_draw(view, 0, 385);
demo_text(640, 345, "GMRender3D: levels as meshes with index buffers", DEMO_TEXT, 26, fa_center);
if (++frame == 20)
{
    check(_r == Render3DError.Ok, $"the scene is drawn on path {render3d_get_path()}");
    screen_save(game_save_id + "gmmeshopt_autotest_examples.png");
}
if (frame == 24)
{
    gltf[0].destroy();
    gltf[1].destroy();
    render3d_end();
    finish();
}
