if (!overlay_visible || last_report == noone) exit;

var pad = 10;
var box_w = 300;
var box_h = 162;

draw_set_alpha(0.88);
draw_rectangle_colour(pad, pad, pad + box_w, pad + box_h, c_black, c_black, c_black, c_black, false);
draw_set_alpha(1);
draw_rectangle_colour(pad, pad, pad + box_w, pad + box_h, c_lime, c_lime, c_lime, c_lime, true);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(f_one);

var s = last_report.summary;
draw_text_colour(pad + 6, pad + 6, "QA TEST RUNNER (F9: Re-run | F10: Hide)", c_yellow, c_yellow, c_yellow, c_yellow, 1);
draw_text_colour(pad + 6, pad + 20, "Result: " + string(s.passed) + "/" + string(s.total) + " PASSED (" + string_format(s.pass_rate, 1, 1) + "%)", c_lime, c_lime, c_lime, c_lime, 1);

var y_pos = pad + 36;
for (var i = 0; i < array_length(last_report.cases); i++) {
    var c = last_report.cases[i];
    var col = (c.status == "PASS") ? c_white : c_red;
    draw_text_colour(pad + 6, y_pos, "[" + c.status + "] " + c.id + ": " + c.name, col, col, col, col, 1);
    y_pos += 11;
}