if (!global.debug_enable || !global.overlay) {
	exit;
}

draw_set_font(fntMenu3);
draw_set_color(c_white);
draw_set_halign(fa_right);
draw_text_outline(780, 20, $"Song: {string_format(time, 1, 2)}s", c_black);
draw_text_outline(780, 40, $"Start from: {global.avo_start_time}s (numpad + / -, then restart)", c_black);
draw_text_outline(780, 60, $"Cherries: {instance_number(objAvoCherry)}", c_black);
draw_set_halign(fa_left);
