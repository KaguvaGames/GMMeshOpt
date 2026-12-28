/// @desc Texts and buttons
if (page != undefined)
{
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 26, "GMMeshOpt", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 124, "Detail levels, strips, packed vertices and small files for 3D models in GameMaker", DEMO_SOFT, 26, fa_center);
var _cards = [
    ["army", "Army", "1,600 helmets at sunset, 23,358\ntriangles each, and a mirror"],
    ["levels", "Detail levels", "One helmet, side by side,\nfrom 23,358 triangles down"],
    ["field", "By distance", "576 helmets, each with the level\nthat its distance allows"],
    ["size", "Size", "What strips, packed vertices\nand compressed files save"],
    ["speed", "Speed", "Measured on this computer:\nwhat helps, and what does not"],
    ["tests", "Self-test", "Every function, wrong input\nand damaged files"]];
var _go = "";
for (var _i = 0; _i < 6; _i++)
{
    var _x = 70 + (_i mod 2) * 580, _y = 186 + (_i div 2) * 156;
    var _over = demo_mouse_in(_x, _y, 560, 142);
    demo_round(_x, _y, 560, 142, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 22, 8, 98, demo_level_color(_i + 1), 6);
    demo_text(_x + 32, _y + 12, _cards[_i][1], c_white, 36);
    demo_text(_x + 32, _y + 62, _cards[_i][2], DEMO_SOFT, 24);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
var _ready = meshopt_is_ready();
demo_text(DEMO_W / 2, 668, _ready ? $"{meshopt_get_version()} with meshoptimizer {meshopt_library_version()}. Helmet: Michael Pavlovic, CC0" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
