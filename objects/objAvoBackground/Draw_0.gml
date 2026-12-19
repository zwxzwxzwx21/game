draw_set_alpha(alpha);

if (style == "carousel") {
	//Two halves that turn together with the line
	for (var half = 0; half < 2; half++) {
		var color = make_color_hsv(hues[half], 150, 225);
		draw_primitive_begin(pr_trianglefan);
		draw_vertex_color(AVO_INTRO_X, AVO_INTRO_Y, merge_color(color, c_black, 0.5), alpha);

		for (var i = 0; i <= 18; i++) {
			var dir = angle + 180 * half + 10 * i;
			draw_vertex_color(AVO_INTRO_X + lengthdir_x(AVO_CAROUSEL_RADIUS, dir), AVO_INTRO_Y + lengthdir_y(AVO_CAROUSEL_RADIUS, dir), color, alpha);
		}

		draw_primitive_end();
	}
} else if (style == "checker") {
	var size = AVO_BOX_GAP * 2;
	var start = offset - floor(offset / (size * 2)) * size * 2 - size * 2;

	for (var i = 0; start + i * size < room_width; i++) {
		for (var j = 0; j < 5; j++) {
			var dark = ((i + j) % 2 == 0);
			var color = (dark) ? #2B2B2B : #5A5A5A;

			if (rainbow) {
				color = make_color_hsv((clock * 2 + i * 12 + j * 20) % 256, 170, (dark) ? 45 : 80);
			}

			draw_set_color(color);
			draw_rectangle(start + i * size, j * size - 76, start + (i + 1) * size - 1, (j + 1) * size - 77, false);
		}
	}
}

draw_set_alpha(1);
draw_set_color(c_white);
