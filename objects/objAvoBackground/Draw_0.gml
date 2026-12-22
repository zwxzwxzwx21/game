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
} else if (style == "evil") {
	//Dark room, light around the circle and small lights that fall into it
	var cold = (evil_color % 2 == 0);
	draw_rectangle_color(0, 0, room_width, room_height, #0A0818, #0A0818, #1A0E30, #1A0E30, false);
	gpu_set_blendmode(bm_add);
	draw_set_circle_precision(64);
	draw_circle_color(AVO_INTRO_X, AVO_INTRO_Y, 330 + 25 * pulse, merge_color(c_black, light_now, (0.45 + 0.2 * pulse) * alpha), c_black, false);
	draw_set_circle_precision(12);

	for (var i = 0; i < 70; i++) {
		var part = frac(spots[i][0] + clock * (0.003 + 0.004 * spots[i][2]));
		var spot_dir = spots[i][1] * 360 + 50 * part;
		var spot_len = lerp(520, AVO_CAROUSEL_RADIUS, part);
		draw_circle_color(AVO_INTRO_X + lengthdir_x(spot_len, spot_dir), AVO_INTRO_Y + lengthdir_y(spot_len, spot_dir), 3 + 5 * spots[i][2], merge_color(c_black, light_now, 0.8 * part * alpha), c_black, false);
	}

	gpu_set_blendmode(bm_normal);
	draw_set_circle_precision(24);

	//The half of the player is cold and the one of the evil player is violet, both change on every beat
	for (var half = 0; half < 2; half++) {
		var edge = (half == 0) ? ((cold) ? #2C9CB4 : #3672C4) : ((cold) ? #7C48B8 : #9A4AA4);
		var middle = (half == 0) ? ((cold) ? #0C3C58 : #142A66) : ((cold) ? #2C1258 : #3C1050);
		draw_primitive_begin(pr_trianglefan);
		draw_vertex_color(AVO_INTRO_X, AVO_INTRO_Y, middle, alpha);

		for (var i = 0; i <= 18; i++) {
			var dir = angle + 180 * half + 10 * i;
			draw_vertex_color(AVO_INTRO_X + lengthdir_x(AVO_CAROUSEL_RADIUS, dir), AVO_INTRO_Y + lengthdir_y(AVO_CAROUSEL_RADIUS, dir), edge, alpha);
		}

		draw_primitive_end();
	}

	//Bent arms like in a whirl, they turn against the line
	gpu_set_blendmode(bm_add);

	for (var i = 0; i < 6; i++) {
		draw_primitive_begin(pr_trianglestrip);

		for (var j = 0; j <= 12; j++) {
			var arm_len = AVO_CAROUSEL_RADIUS * j / 12;
			var arm_dir = 60 * i - clock * 0.8 + 9 * j;
			var arm_light = merge_color(c_black, c_white, (0.06 + 0.12 * pulse) * alpha * j / 12);
			draw_vertex_color(AVO_INTRO_X + lengthdir_x(arm_len, arm_dir), AVO_INTRO_Y + lengthdir_y(arm_len, arm_dir), arm_light, 1);
			draw_vertex_color(AVO_INTRO_X + lengthdir_x(arm_len, arm_dir + 24), AVO_INTRO_Y + lengthdir_y(arm_len, arm_dir + 24), arm_light, 1);
		}

		draw_primitive_end();
	}

	gpu_set_blendmode(bm_normal);
} else if (style == "stripes") {
	//Wide slanted stripes. Not too dark and not too bright, black and white shapes have to be visible on both of them
	var stripe_tone = 232 + 14 * dsin(clock * 1.5);
	var dark_stripe = make_color_hsv(stripe_tone, 150, 72 + 26 * pulse);
	var light_stripe = make_color_hsv(stripe_tone, 135, 104 + 34 * pulse);
	draw_rectangle_color(0, 0, room_width, room_height, dark_stripe, dark_stripe, dark_stripe, dark_stripe, false);
	draw_primitive_begin(pr_trianglelist);

	for (var i = -4; i < 6; i++) {
		var stripe_x = i * 180 + (clock * 1.6) % 180;
		draw_vertex_color(stripe_x + 304, 0, light_stripe, alpha);
		draw_vertex_color(stripe_x + 394, 0, light_stripe, alpha);
		draw_vertex_color(stripe_x, room_height, light_stripe, alpha);
		draw_vertex_color(stripe_x + 394, 0, light_stripe, alpha);
		draw_vertex_color(stripe_x + 90, room_height, light_stripe, alpha);
		draw_vertex_color(stripe_x, room_height, light_stripe, alpha);
	}

	draw_primitive_end();
} else if (style == "checker") {
	var size = AVO_BOX_GAP * 2;
	var start = offset - floor(offset / (size * 2)) * size * 2 - size * 2;

	for (var i = 0; start + i * size < room_width; i++) {
		for (var j = 0; j < 5; j++) {
			var dark = ((i + j) % 2 == 0);
			var color = (dark) ? #2B2B2B : #5A5A5A;

			if (rainbow > 0) {
				color = merge_color(color, make_color_hsv((clock * 2 + i * 12 + j * 20) % 256, 170, (dark) ? 45 : 80), rainbow);
			}

			draw_set_color(color);
			draw_rectangle(start + i * size, j * size - 76, start + (i + 1) * size - 1, (j + 1) * size - 77, false);
		}
	}

	//Squares of 4x4 cherries that cover almost everything, they change their color on every beat
	if (boxes_now > 0) {
		var beat = floor((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT + 0.01);

		for (var i = 0; i < 7 * 5 * 16; i++) {
			var box = i div 16;
			var box_x = box % 7;
			var box_y = box div 7;
			var white = ((box_x + box_y + beat) % 2 == 0);
			draw_sprite_ext(sprAvoCherry, 0, 49 + box_x * 105 + 23 * (i % 4), 49 + box_y * 109 + 23 * (i div 4 % 4) , 1.05, 1.05, 0, (white) ? c_white : c_black, alpha * boxes_now * ((white) ? 0.2 : 0.4));
		}
	}
} else if (style == "tunnel") {
	//Squares (or other shapes) that come closer and turn, the color changes slowly
	var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);

	for (var i = 11; i >= 0; i--) {
		var near = (i + frac(clock * 0.03)) / 12;
		var size = 720 * near * near;
		var turn = 45 + near * 60 + clock * 0.4;
		draw_set_color(make_color_hsv(hue_middle + ((corners == 4) ? 50 : 22) * dsin(hue + clock * 0.5 + near * 100), 190, (22 + 34 * near + 14 * beat) * (((i - floor(clock * 0.03)) % 2 == 0) ? 1 : 0.55)));
		draw_primitive_begin(pr_trianglefan);

		for (var j = 0; j < corners; j++) {
			draw_vertex(AVO_INTRO_X + lengthdir_x(size, turn + 360 / corners * j), AVO_INTRO_Y + lengthdir_y(size, turn + 360 / corners * j));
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
} else if (style == "miku") {
	//Dark teal, columns of light that jump in the rhythm like an equalizer and small lights that rise
	var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
	draw_rectangle_color(0, 0, room_width, room_height, #061420, #061420, #0C3440, #0C3440, false);
	gpu_set_blendmode(bm_add);

	for (var i = 0; i < 25; i++) {
		var bar_height = 90 + 130 * abs(dsin(clock * (1.1 + spots[i][0]) + i * 67)) + 110 * spots[i][1] * beat * beat;
		var bar_color = merge_color(c_black, (i % 4 == 3) ? #8C2C5C : #14807C, 0.42 * alpha);

		for (var j = 0; j < bar_height; j += 16) {
			var tile = merge_color(bar_color, c_black, j / bar_height * 0.8);
			draw_rectangle_color(i * 32 + 3, 604 - j - 12, i * 32 + 28, 604 - j, tile, tile, tile, tile, false);
			draw_rectangle_color(i * 32 + 3, 4 + j * 0.6, i * 32 + 28, 4 + j * 0.6 + 6, tile, tile, tile, tile, false);
		}
	}

	for (var i = 0; i < 70; i++) {
		var spot_x = spots[i][0] * 800 + dsin(clock + i * 50) * 14;
		var spot_y = 608 - frac(spots[i][1] + clock * 0.001 * (1 + 3 * spots[i][2])) * 620;
		draw_circle_color(spot_x, spot_y, 3 + 5 * spots[i][2], merge_color(c_black, (i % 5 == 0) ? #FF80B8 : #40E0D0, (0.2 + 0.15 * beat) * alpha), c_black, false);
	}

	gpu_set_blendmode(bm_normal);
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
} else if (style == "dusk") {
	//Brighter than the rest, with big soft lights that move slowly
	draw_rectangle_color(0, 0, room_width, room_height, #34406E, #34406E, #5E4478, #5E4478, false);
	gpu_set_blendmode(bm_add);

	for (var i = 0; i < 16; i++) {
		var spot_x = spots[i][0] * 800 + 60 * dsin(clock * 0.5 + i * 47);
		var spot_y = spots[i][1] * 608 + 40 * dcos(clock * 0.4 + i * 71);
		draw_circle_color(spot_x, spot_y, 60 + 110 * spots[i][2], merge_color(c_black, (i % 2 == 0) ? #4060A0 : #8050A0, 0.28 * alpha), c_black, false);
	}

	gpu_set_blendmode(bm_normal);
} else if (style == "shapes") {
	//Fake shapes made of cherries, dark and see-through so they don't look like the real ones
	var top = make_color_hsv(165 + 38 * dsin(clock * 0.7), 150, 42);
	var bottom = make_color_hsv(190 + 38 * dsin(clock * 0.7 + 50), 165, 64);
	draw_rectangle_color(0, 0, room_width, room_height, top, top, bottom, bottom, false);

	for (var i = 0; i < array_length(fakes); i++) {
		var fake = fakes[i];
		var scale = lerp(0.28, 0.65, fake.near);
		var move = lerp(0.02, 0.2, fake.near);
		var fake_x = fake.x - look_x * move;
		var fake_y = fake.y - look_y * move;

		for (var j = 0; j < array_length(fake.points); j++) {
			var point = fake.points[j];
			var len = point_distance(0, 0, point[0], point[1]) * fake.size;
			var dir = point_direction(0, 0, point[0], point[1]) + fake.angle;
			draw_sprite_ext(sprAvoCherry, 0, fake_x + lengthdir_x(len, dir), fake_y + lengthdir_y(len, dir), scale, scale, 0, fake.color, alpha * AVO_FAKE_ALPHA);
		}
	}
} else if (style == "corridor") {
	//A corridor in the shape of the screen that flies to the camera, its end is where the player isn't
	var count = 13;
	var travel = clock * 0.035;
	var beat = frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
	var end_x = AVO_INTRO_X - look_x * 0.35;
	var end_y = AVO_INTRO_Y - look_y * 0.35;
	draw_set_color(#05040C);
	draw_rectangle(-100, -100, room_width + 100, room_height + 100, false);

	for (var i = 0; i < count; i++) {
		var part = (i + frac(travel)) / count;
		var size1 = avo_corridor_size(part);
		var size2 = avo_corridor_size(part + 1 / count);
		var light_part = ((i - floor(travel)) % 2 == 0) ? 1 : 0.5;
		var near_color = merge_color(c_black, merge_color(#1C0820, light_now, 0.5 + 0.4 * part), (0.2 + 0.32 * part) * light_part);
		var far_color = merge_color(c_black, near_color, 0.55);

		//All 4 walls between two edges
		draw_primitive_begin(pr_trianglestrip);

		for (var j = 0; j <= 4; j++) {
			var side_x = (j % 4 == 0 || j % 4 == 3) ? -1 : 1;
			var side_y = (j % 4 < 2) ? -1 : 1;
			draw_vertex_color(lerp(end_x, AVO_INTRO_X, size1) + side_x * 400 * size1, lerp(end_y, AVO_INTRO_Y, size1) + side_y * 304 * size1, far_color, alpha);
			draw_vertex_color(lerp(end_x, AVO_INTRO_X, size2) + side_x * 400 * size2, lerp(end_y, AVO_INTRO_Y, size2) + side_y * 304 * size2, near_color, alpha);
		}

		draw_primitive_end();
	}

	gpu_set_blendmode(bm_add);

	//Edges, on every beat a light runs through them to the camera
	for (var i = 0; i < count; i++) {
		var part = (i + frac(travel)) / count;
		var size = avo_corridor_size(part);
		var shine = max(1 - abs(part - beat * 1.2) * 6, 0);
		var mid_x = lerp(end_x, AVO_INTRO_X, size);
		var mid_y = lerp(end_y, AVO_INTRO_Y, size);
		var edge = merge_color(c_black, light_now, (0.12 + 0.3 * part + 0.45 * shine) * alpha);
		var thick = 1 + 3 * part + 3 * shine;
		draw_line_width_color(mid_x - 400 * size, mid_y - 304 * size, mid_x + 400 * size, mid_y - 304 * size, thick, edge, edge);
		draw_line_width_color(mid_x - 400 * size, mid_y + 304 * size, mid_x + 400 * size, mid_y + 304 * size, thick, edge, edge);
		draw_line_width_color(mid_x - 400 * size, mid_y - 304 * size, mid_x - 400 * size, mid_y + 304 * size, thick, edge, edge);
		draw_line_width_color(mid_x + 400 * size, mid_y - 304 * size, mid_x + 400 * size, mid_y + 304 * size, thick, edge, edge);
	}

	//Lines along the walls
	var line_color = merge_color(c_black, light_now, 0.22 * alpha);
	var last = 1.5;

	for (var i = -2; i <= 2; i++) {
		for (var j = -1; j <= 1; j += 2) {
			draw_line_color(end_x, end_y, AVO_INTRO_X + i / 2 * 400 * last, AVO_INTRO_Y + j * 304 * last, c_black, line_color);
			draw_line_color(end_x, end_y, AVO_INTRO_X + j * 400 * last, AVO_INTRO_Y + i / 2 * 304 * last, c_black, line_color);
		}
	}

	//Sparks that fly out of the end of it
	for (var i = 0; i < 60; i++) {
		var far = frac(spots[i][0] + clock * 0.008 * (1 + spots[i][2]));
		var size = avo_corridor_size(far);
		var dir = spots[i][1] * 360;
		var dist = 130 + 230 * spots[i][2];
		var spark = merge_color(c_black, merge_color(light_now, c_white, 0.5), far * 0.7 * alpha);
		var spark_x = lerp(end_x, AVO_INTRO_X, size) + lengthdir_x(dist * size, dir);
		var spark_y = lerp(end_y, AVO_INTRO_Y, size) + lengthdir_y(dist * size, dir);
		draw_line_width_color(spark_x, spark_y, spark_x + lengthdir_x(dist * size * 0.12 + 1, dir), spark_y + lengthdir_y(dist * size * 0.12 + 1, dir), 1 + 2 * far, c_black, spark);
	}

	//Light at the end
	draw_circle_color(end_x, end_y, 60 + 25 * (1 - beat), merge_color(c_black, light_now, 0.5 * alpha), c_black, false);
	gpu_set_blendmode(bm_normal);
} else if (style == "halo") {
	//Soft light behind the platform, two beams that swing over it, flat rings that go out of it on every beat,
	//blurry lights far away and small lights that rise
	var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
	var mid_y = AVO_PRE_Y - 6;
	var tone = 208 + 18 * dsin(clock * 0.5); //The same violet colors as the cube before it, they change slowly
	var top = make_color_hsv(tone, 200, 24);
	var bottom = make_color_hsv(tone + 6, 200, 50);
	draw_rectangle_color(0, 0, room_width, room_height, top, top, bottom, bottom, false);
	gpu_set_blendmode(bm_add);
	draw_set_circle_precision(24);

	for (var i = 0; i < 10; i++) {
		var spot = spots[60 + i];
		var spot_x = spot[0] * 800 + 40 * dsin(clock * 0.4 + i * 47);
		var spot_y = spot[1] * 608 + 30 * dcos(clock * 0.3 + i * 71);
		draw_circle_color(spot_x, spot_y, 30 + 50 * spot[2], merge_color(c_black, make_color_hsv(tone + ((i % 2 == 0) ? -22 : 22), 190, 110), 0.4 * alpha), c_black, false);
	}

	draw_set_circle_precision(64);
	draw_circle_color(AVO_INTRO_X, mid_y, 250, merge_color(c_black, make_color_hsv(tone - 8, 190, 110), (0.45 + 0.15 * beat) * alpha), c_black, false);

	//Beams from the top corners, they cross over the platform
	draw_primitive_begin(pr_trianglelist);

	for (var i = -1; i <= 1; i += 2) {
		var top_x = AVO_INTRO_X + i * 340;
		var dir = point_direction(top_x, -30, AVO_INTRO_X, mid_y) + 8 * dsin(clock * 0.7 + i * 90);
		draw_vertex_color(top_x, -30, merge_color(c_black, make_color_hsv(tone - 16, 160, 150), (0.26 + 0.08 * beat) * alpha), 1);
		draw_vertex_color(top_x + lengthdir_x(800, dir - 6), -30 + lengthdir_y(800, dir - 6), c_black, 1);
		draw_vertex_color(top_x + lengthdir_x(800, dir + 6), -30 + lengthdir_y(800, dir + 6), c_black, 1);
	}

	draw_primitive_end();

	//Flat rings like on water, a new one on every beat
	for (var i = 0; i < 3; i++) {
		var part = (i + 1 - beat) / 3;
		var size = 40 + 330 * part;
		draw_set_color(merge_color(c_black, make_color_hsv(tone, 120, 220), 0.4 * (1 - part) * min(part * 6, 1) * alpha));

		for (var j = 0; j < 2; j++) {
			draw_ellipse(AVO_INTRO_X - size - j, mid_y + 14 - size * 0.2 - j, AVO_INTRO_X + size + j, mid_y + 14 + size * 0.2 + j, true);
		}
	}

	draw_set_circle_precision(24);

	for (var i = 0; i < 60; i++) {
		var spot_x = spots[i][0] * 800 + dsin(clock + i * 50) * 12;
		var spot_y = 608 - frac(spots[i][1] + clock * 0.001 * (1 + 3 * spots[i][2])) * 620;
		draw_set_color(merge_color(c_black, make_color_hsv(tone, 70, 235), (0.16 + 0.08 * (i % 3) + 0.1 * beat) * alpha));
		draw_circle(spot_x, spot_y, 1 + (i % 3) * 0.8, false);
	}

	gpu_set_blendmode(bm_normal);
} else if (style == "vortex") {
	//Everything gets pulled into a hole far behind the room, in colors that the cherries don't have
	var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
	var mid_x = AVO_INTRO_X + look_x * 0.35;
	var mid_y = AVO_INTRO_Y + look_y * 0.35;
	draw_set_circle_precision(64);
	draw_set_color( #030814);
	draw_rectangle(0, 0, room_width, room_height, false);
	draw_circle_color(mid_x, mid_y, 760, #0C3446, #04081C, false);
	gpu_set_blendmode(bm_add);

	//Arms: bright on one edge and nothing on the other one
	for (var i = 0; i < 9; i++) {
		var arm = merge_color(c_black, (i % 3 == 0) ? #20B0A8 : ((i % 3 == 1) ? #1C64C8 : #145C80), (0.3 + 0.1 * beat) * alpha);
		draw_primitive_begin(pr_trianglestrip);

		for (var j = 0; j <= 26; j++) {
			var dist = 24 * power(1.145, j);
			var dir = 40 * i + clock * 0.9 + j * 11;
			var color = merge_color(c_black, arm, min(j / 8, 1));
			draw_vertex_color(mid_x + lengthdir_x(dist, dir), mid_y + lengthdir_y(dist, dir), color, 1);
			draw_vertex_color(mid_x + lengthdir_x(dist, dir + 30), mid_y + lengthdir_y(dist, dir + 30), c_black, 1);
		}

		draw_primitive_end();
	}

	//Rings that fall into it, one on every beat
	for (var i = 0; i < 4; i++) {
		var part = (i + beat) / 4;
		var ring = merge_color(c_black, #40C0D0, 0.3 * min(part * 3, 1) * (1 - part) * alpha);
		draw_set_color(ring);

		for (var j = 0; j < 4; j++) {
			draw_circle(mid_x, mid_y, 30 + 480 * part * part + j, true);
		}
	}

	draw_set_circle_precision(24);

	//Dust on the same way, it turns faster close to the middle
	for (var i = 0; i < 70; i++) {
		var far = 1 - frac(spots[i][0] + clock * 0.004 * (1 + spots[i][2]));
		var dist = 24 + 520 * far * far;
		var dir = spots[i][1] * 360 + clock * 0.9 + 81 * ln(dist / 24);
		var dust = merge_color(c_black, (i % 2 == 0) ? #90FFF0 : #80B0FF, 0.7 * min((1 - far) * 6, 1) * min(far * 3, 1) * alpha);
		var tail = dist * 1.07 + 3;
		draw_line_width_color(mid_x + lengthdir_x(dist, dir), mid_y + lengthdir_y(dist, dir), mid_x + lengthdir_x(tail, dir + 5.5), mid_y + lengthdir_y(tail, dir + 5.5), 1 + 1.5 * far, dust, c_black);
	}

	gpu_set_blendmode(bm_normal);
}

draw_set_alpha(1);
draw_set_color(c_white);
