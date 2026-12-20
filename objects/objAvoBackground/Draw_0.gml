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
} else if (style == "sunset") {
	//A big sun behind mountains and a grid of light that moves to the camera. Everything is a bit dark, the cherries have to be visible
	var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
	var horizon = 392;
	var sun_x = AVO_INTRO_X - look_x * 0.06;
	var sun_y = 282 - look_y * 0.04;
	var sun_size = 104 + 3 * beat;
	draw_rectangle_color(0, 0, room_width, 150, #05051A, #05051A, #080822, #080822, false);
	draw_rectangle_color(0, 150, room_width, horizon, #080822, #080822, #4A1450, #4A1450, false);
	gpu_set_blendmode(bm_add);

	//Stars that blink
	for (var i = 0; i < 70; i++) {
		var shine = merge_color(c_black, (i % 3 == 0) ? #80D0FF : #E0C0FF, alpha * (0.3 + 0.3 * dsin(clock * (2 + i % 4) + i * 70)));
		var star_x = spots[i][0] * room_width - look_x * 0.03;
		var star_y = 60 + spots[i][1] * 300;
		var star_size = 1 + spots[i][2] * 2.5;
		draw_line_width_color(star_x - star_size, star_y, star_x + star_size, star_y, 1, shine, shine);
		draw_line_width_color(star_x, star_y - star_size, star_x, star_y + star_size, 1, shine, shine);
	}

	draw_set_circle_precision(64);
	draw_circle_color(sun_x, sun_y, sun_size * 2, merge_color(c_black, #A02890, (0.45 + 0.15 * beat) * alpha), c_black, false);
	draw_set_circle_precision(24);
	gpu_set_blendmode(bm_normal);

	//The sun, stripes without it move down and get thicker
	draw_primitive_begin(pr_trianglelist);

	for (var row = -sun_size; row < sun_size; row += 2) {
		var part = (row / sun_size + 1) / 2;
		var stripe = frac(part * 8 - clock * 0.008);

		if (part > 0.35 && stripe < (part - 0.35) * 0.85) {
			continue;
		}

		var half = sqrt(max(sqr(sun_size) - sqr(row), 0));
		var color = merge_color( #7048C8, #B02468, part);
		draw_vertex_color(sun_x - half, sun_y + row, color, alpha * 0.8);
		draw_vertex_color(sun_x + half, sun_y + row, color, alpha * 0.8);
		draw_vertex_color(sun_x - half, sun_y + row + 2, color, alpha * 0.8);
		draw_vertex_color(sun_x + half, sun_y + row, color, alpha * 0.8);
		draw_vertex_color(sun_x - half, sun_y + row + 2, color, alpha * 0.8);
		draw_vertex_color(sun_x + half, sun_y + row + 2, color, alpha * 0.8);
	}

	draw_primitive_end();

	//Two rows of mountains, the closer ones are darker and move more
	for (var row = 0; row < 2; row++) {
		var width = 46 + 18 * row;
		var move = -look_x * (0.08 + 0.05 * row) - width;
		draw_primitive_begin(pr_trianglestrip);

		for (var i = 0; i * width < room_width + width * 3; i++) {
			var peak = (i % 2 == 0) ? 8 + 14 * spots[i + row * 25][2] : 30 + 42 * spots[i + row * 25][2] - 14 * row;
			peak += 26 * abs(i * width + move - sun_x) / 400; //Lower in front of the sun
			draw_vertex_color(i * width + move, horizon - peak, (row == 0) ? #3C1858 : #1C0C38, alpha);
			draw_vertex_color(i * width + move, horizon + 2, (row == 0) ? #641C64 : #30104C, alpha);
		}

		draw_primitive_end();
	}

	//The ground
	draw_rectangle_color(0, horizon, room_width, room_height, #240A3C, #240A3C, #08041C, #08041C, false);
	gpu_set_blendmode(bm_add);

	for (var i = -16; i <= 16; i++) {
		var line = merge_color(c_black, #D040E0, (0.3 + 0.12 * beat) * alpha);
		draw_line_width_color(AVO_INTRO_X + i * 26 - look_x * 0.1, horizon, AVO_INTRO_X + i * 125 - look_x * 0.35, room_height, 1.5, merge_color(c_black, line, 0.4), line);
	}

	for (var i = 0; i < 12; i++) {
		var near = (i + frac(clock * 0.04)) / 12;
		var line = merge_color(c_black, #D040E0, (0.12 + 0.35 * near + 0.12 * beat) * alpha);
		var line_y = horizon + (room_height - horizon) * near * near;
		draw_line_width_color(0, line_y, room_width, line_y, 1 + 1.5 * near, line, line);
	}

	//Light on the horizon
	var shine = merge_color(c_black, #FF60C0, (0.35 + 0.2 * beat) * alpha);
	draw_rectangle_color(0, horizon - 14, room_width, horizon, c_black, c_black, shine, shine, false);
	draw_rectangle_color(0, horizon, room_width, horizon + 10, shine, shine, c_black, c_black, false);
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
