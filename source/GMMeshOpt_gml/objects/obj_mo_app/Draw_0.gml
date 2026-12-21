/// @desc The page's 3D part
draw_clear(DEMO_BACK);
if (page != undefined && meshopt_is_ready()) page.scene();
