if (fade > 0) {
	shader_set(shdAvoGrey);

	for (var i = 0; i < array_length(pictures); i++) {
		var picture = pictures[i];
		shader_set_uniform_f(grey_uniform, picture.grey);
		draw_sprite_stretched_ext(picture.sprite, 0, picture.x, picture.y, picture.width, picture.height, c_white, fade);
	}

	shader_reset();
}

#region Panel
if (panel != undefined) {
	var left = panel[0];
	var top = panel[1];
	var right = panel[2];
	var bottom = panel[3];
	var height = bottom - top;

	if (panel_style == "water") {
		draw_rectangle_color(left, top, right, bottom, #3F9FD8, #3F9FD8, #0E2A5C, #0E2A5C, false);
		draw_set_color(#9FDCFF);
		draw_set_alpha(0.25);

		//Waves that go down, it looks like swimming up even more
		for (var i = 0; i < 7; i++) {
			var wave_y = top + (clock * 3 + i * height / 7) % height;

			for (var wave_x = left; wave_x < right; wave_x += 16) {
				var y1 = wave_y + dsin(wave_x * 4 + clock * 6) * 4;
				var y2 = wave_y + dsin((wave_x + 16) * 4 + clock * 6) * 4;
				draw_line_width(wave_x, clamp(y1, top, bottom), wave_x + 16, clamp(y2, top, bottom), 2);
			}
		}
	} else if (panel_style == "fall") {
		draw_rectangle_color(left, top, right, bottom, #141830, #141830, #2C1638, #2C1638, false);
		draw_set_color(c_white);
		draw_set_alpha(0.2);

		//Lines that go up quickly
		for (var i = 0; i < 16; i++) {
			var line_x = left + 6 + (i * 61) % (right - left - 12);
			var line_y = bottom - (clock * (9 + i % 4 * 2) + i * 97) % height;
			draw_line_width(line_x, line_y, line_x, min(line_y + 50, bottom), 2);
		}
	} else if (panel_style == "bars") {
		//Bars that jump from the top and from the bottom on every beat
		var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
		var size = (right - left) / 12;
		draw_rectangle_color(left, top, right, bottom, #10132A, #10132A, #221238, #221238, false);

		for (var i = 0; i < 12; i++) {
			var long = 30 + 60 * (0.5 + 0.5 * dsin(i * 73 + clock * 2.3)) + 90 * beat * beat * (0.4 + 0.6 * abs(dsin(i * 131)));
			var bar_x = left + size * i;
			var color = make_color_hsv(150 + 60 * (0.5 + 0.5 * dsin(i * 30 + clock)), 170, 95);
			draw_rectangle_color(bar_x + 2, top, bar_x + size - 2, top + long, color, color, #10132A, #10132A, false);
			draw_rectangle_color(bar_x + 2, bottom - long, bar_x + size - 2, bottom, #221238, #221238, color, color, false);
		}
	} else {
		draw_rectangle_color(left, top, right, bottom, #171B2E, #171B2E, #171B2E, #171B2E, false);
	}

	draw_set_alpha(1);
	draw_set_color(c_white);
	draw_line_width(left, top, left, bottom, 3);
	draw_line_width(right, top, right, bottom, 3);
	draw_line_width(left, top, right, top, 3);
	draw_line_width(left, bottom, right, bottom, 3);
}
#endregion
