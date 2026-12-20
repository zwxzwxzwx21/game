draw_set_alpha(alpha);

if (style == "carousel") {
	//Around the circle: soft light in the color of its lights and thin rings that slowly go outwards
	draw_set_circle_precision(64);
	draw_circle_color(AVO_INTRO_X, AVO_INTRO_Y, 520, merge_color( #10121F, light_now, 0.42), #0B0C16, false);

	for (var i = 0; i < 5; i++) {
		var part = frac(clock * 0.004 + i / 5);
		draw_set_alpha(alpha * 0.22 * (1 - part) * min(part * 8, 1));
		draw_set_color(merge_color(light_now, c_white, 0.3));

		for (var j = 0; j < 3; j++) {
			draw_circle(AVO_INTRO_X, AVO_INTRO_Y, AVO_CAROUSEL_RADIUS + 10 + 300 * part + j, true);
		}
	}

	draw_set_circle_precision(24);
	draw_set_alpha(alpha);

	//Two halves that turn together with the line
	for (var half = 0; half < 2; half++) {
		var colors = AVO_HALF_COLORS[halves[half]];
		draw_primitive_begin(pr_trianglefan);
		draw_vertex_color(AVO_INTRO_X, AVO_INTRO_Y, colors[1], alpha);

		for (var i = 0; i <= 18; i++) {
			var dir = angle + 180 * half + 10 * i;
			draw_vertex_color(AVO_INTRO_X + lengthdir_x(AVO_CAROUSEL_RADIUS, dir), AVO_INTRO_Y + lengthdir_y(AVO_CAROUSEL_RADIUS, dir), colors[0], alpha);
		}

		draw_primitive_end();
	}

	//Rays of light that turn the other way, brighter on every beat
	gpu_set_blendmode(bm_add);
	draw_primitive_begin(pr_trianglelist);

	for (var i = 0; i < 12; i++) {
		var ray_dir = 30 * i - clock * 0.6;
		var light = merge_color(c_black, c_white, (0.1 + 0.2 * pulse) * alpha);

		for (var j = -1; j <= 1; j += 2) {
			draw_vertex_color(AVO_INTRO_X, AVO_INTRO_Y, c_black, 1);
			draw_vertex_color(AVO_INTRO_X + lengthdir_x(AVO_CAROUSEL_RADIUS, ray_dir), AVO_INTRO_Y + lengthdir_y(AVO_CAROUSEL_RADIUS, ray_dir), light, 1);
			draw_vertex_color(AVO_INTRO_X + lengthdir_x(AVO_CAROUSEL_RADIUS, ray_dir + 8 * j), AVO_INTRO_Y + lengthdir_y(AVO_CAROUSEL_RADIUS, ray_dir + 8 * j), c_black, 1);
		}
	}

	draw_primitive_end();
	gpu_set_blendmode(bm_normal);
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
} else if (style == "tunnel") {
	//Squares that come closer and turn, the color changes slowly
	var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);

	for (var i = 11; i >= 0; i--) {
		var near = (i + frac(clock * 0.03)) / 12;
		var size = 720 * near * near;
		var turn = 45 + near * 60 + clock * 0.4;
		draw_set_color(make_color_hsv(185 + 50 * dsin(hue + clock * 0.5 + near * 100), 190, (22 + 34 * near + 14 * beat) * (((i - floor(clock * 0.03)) % 2 == 0) ? 1 : 0.55)));
		draw_primitive_begin(pr_trianglefan);

		for (var j = 0; j < 4; j++) {
			draw_vertex(AVO_INTRO_X + lengthdir_x(size, turn + 90 * j), AVO_INTRO_Y + lengthdir_y(size, turn + 90 * j));
		}

		draw_primitive_end();
	}
} else if (style == "stars" || style == "night") {
	var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
	var top = make_color_hsv(150 + hue * 0.25, 170, 34 + 12 * beat);
	var bottom = make_color_hsv(175 + hue * 0.25, 190, (style == "night") ? 80 : 46);
	draw_rectangle_color(0, 0, room_width, room_height, top, top, bottom, bottom, false);

	for (var i = 0; i < 70; i++) {
		if (style == "stars") {
			//They fly out of the middle
			var far = frac(spots[i][0] + clock * 0.004 * (1 + 2 * spots[i][2]));
			var dir = spots[i][1] * 360;
			var dist = far * far * 560;
			draw_set_alpha(alpha * far);
			draw_line_width(AVO_INTRO_X + lengthdir_x(dist, dir), AVO_INTRO_Y + lengthdir_y(dist, dir), AVO_INTRO_X + lengthdir_x(dist * 1.06 + 2, dir), AVO_INTRO_Y + lengthdir_y(dist * 1.06 + 2, dir), 1 + far * 2);
		} else {
			//Lights that rise slowly
			var spot_x = spots[i][0] * 800 + dsin(clock + i * 50) * 14;
			var spot_y = 608 - frac(spots[i][1] + clock * 0.0012 * (1 + 3 * spots[i][2])) * 620;
			draw_set_alpha(alpha * (0.15 + 0.1 * (i % 3) + 0.15 * beat));
			draw_circle(spot_x, spot_y, 2 + i % 4, false);
		}
	}
} else if (style == "rays") {
	//Wide rays out of the middle of the map and circles that shrink to it, so it's clear where to go
	var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
	draw_rectangle_color(0, 0, room_width, room_height, #10142E, #10142E, #1C1238, #1C1238, false);
	draw_primitive_begin(pr_trianglelist);

	for (var i = 0; i < 14; i++) {
		var ray_dir = 360 / 14 * i + clock * 0.25;
		draw_vertex_color(AVO_INTRO_X, AVO_INTRO_Y, #3A3F86, alpha * (0.5 + 0.2 * beat));
		draw_vertex_color(AVO_INTRO_X + lengthdir_x(560, ray_dir - 6), AVO_INTRO_Y + lengthdir_y(560, ray_dir - 6), #2A2460, alpha * 0.12);
		draw_vertex_color(AVO_INTRO_X + lengthdir_x(560, ray_dir + 6), AVO_INTRO_Y + lengthdir_y(560, ray_dir + 6), #2A2460, alpha * 0.12);
	}

	draw_primitive_end();
	draw_set_circle_precision(64);
	draw_set_color(#8088E0);

	for (var i = 0; i < 4; i++) {
		var part = frac(i / 4 - clock * 0.004 + 10);
		draw_set_alpha(alpha * 0.25 * min((1 - part) * 4, 1) * part);

		for (var j = 0; j < 3; j++) {
			draw_circle(AVO_INTRO_X, AVO_INTRO_Y, 40 + 440 * part + j, true);
		}
	}

	draw_set_circle_precision(24);
} else if (style == "diamonds") {
	//A grid of diamonds, waves go through it from the middle on every beat
	var wave = (objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT;
	draw_rectangle_color(0, 0, room_width, room_height, #0C1C2C, #0C1C2C, #142040, #142040, false);

	for (var i = 0; i <= 20; i++) {
		draw_primitive_begin(pr_trianglelist); //Every column separately, there is a limit of points

		for (var j = 0; j <= 15; j++) {
			var spot_x = i * 40;
			var spot_y = j * 40 + ((i % 2 == 0) ? 0 : 20);
			var near = 1 - frac(wave - point_distance(spot_x, spot_y, AVO_INTRO_X, AVO_SMALL_Y) / 420 + 10);
			var size = 4 + 11 * near * near;
			var color = make_color_hsv(135 + 35 * dsin(i * 18 + j * 12 + clock), 170, 55 + 60 * near);
			draw_vertex_color(spot_x, spot_y - size, color, alpha);
			draw_vertex_color(spot_x - size, spot_y, color, alpha);
			draw_vertex_color(spot_x + size, spot_y, color, alpha);
			draw_vertex_color(spot_x, spot_y + size, color, alpha);
			draw_vertex_color(spot_x - size, spot_y, color, alpha);
			draw_vertex_color(spot_x + size, spot_y, color, alpha);
		}

		draw_primitive_end();
	}
} else if (style == "shapes") {
	//Fake shapes made of cherries, dark and see-through so they don't look like the real ones
	draw_rectangle_color(0, 0, room_width, room_height, #12162C, #12162C, #22163A, #22163A, false);

	for (var i = 0; i < array_length(fakes); i++) {
		var fake = fakes[i];
		var scale = (fake.size > 40) ? 0.6 : 0.3;

		for (var j = 0; j < array_length(fake.points); j++) {
			var point = fake.points[j];
			var len = point_distance(0, 0, point[0], point[1]) * fake.size;
			var dir = point_direction(0, 0, point[0], point[1]) + fake.angle;
			draw_sprite_ext(sprAvoCherry, 0, fake.x + lengthdir_x(len, dir), fake.y + lengthdir_y(len, dir), scale, scale, 0, fake.color, alpha * AVO_FAKE_ALPHA);
		}
	}
}

draw_set_alpha(1);
draw_set_color(c_white);
