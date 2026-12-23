///Attacks from 1:53 to the end, the list of them is at the top of scrAvoAttacks

#region 1:52.7 - 2:00.0 Chasing a crystal on the platforms
#macro AVO_CLOCK_X 400
#macro AVO_CLOCK_Y 304
#macro AVO_CLOCK_RADIUS 96
#macro AVO_SHAFT_X 288 //Middle of the way down between the platforms
#macro AVO_SHAFT_HALF 21 //From its middle to the cherries on both sides

//Beats tapped in the game, in frames of the song. The hand of the clock and the small cherries are on every quarter of a beat
global.avo_chase_beats = [5818, 5829, 5834, 5846, 5857, 5869, 5874, 5880, 5886, 5897, 5903, 5909, 5915, 5919, 5926, 5932, 5938, 5944, 5951, 5956, 5967, 5978, 5991];

function avo_part_chase(timeline) {
	#region Setup
	chase_hand = [];
	chase_rim = [];
	chase_circle = [];
	chase_circle_close = 0; //Frame when the small circle closes
	chase_gate = [];
	chase_floor = [];
	chase_shaft = [];
	chase_lid = [];
	chase_field = noone;
	chase_shots = [];
	chase_touched = false; //Has the player touched the blue field
	chase_jumped = false; //Has the player jumped off the top platform
	chase_look = 0; //How close the camera is to its place for the way down
	chase_crystal = noone;

	//Where the player is at the start of every bar, for starting in the middle
	chase_places = [[350, 343], [180, 279], [104, 183], [130, 87]];

	chase_begin = function() {
		if (!avo_scene(61, 2, "night")) {
			return;
		}

		avo_restore_platforms();
		avo_flash(25);
		instance_destroy(objAvoCherry);
		avo_zoom(1.45);

		var place = chase_places[(started_here) ? clamp(floor((time - avo_bar(61)) / (AVO_BEAT * 4) + 0.02), 0, 3) : 0];
		avo_move_player(place[0], place[1]);
		cam_x = place[0];
		cam_y = place[1];
		chase_floor = avo_floor(42, 758, 562);
		chase_circle = [];
		chase_gate = [];
		chase_shaft = [];
		chase_lid = [];
		chase_shots = [];
		chase_touched = false;
		chase_jumped = false;
		chase_look = 0;
		chase_top_begin();

		//Crystal that shows the way, it flies to its next place
		chase_crystal = avo_draw(AVO_DEPTH_FRONT, -1, function() {
			crystal_x = lerp(crystal_x, goal_x, 0.12);
			crystal_y = lerp(crystal_y, goal_y, 0.12);

			var top = crystal_y - 5 + 4 * dsin(clock * 7);
			var color = make_color_hsv((clock * 3) % 256, 130, 255);
			gpu_set_blendmode(bm_add);
			draw_circle_color(crystal_x, top, 34 + 5 * dsin(clock * 12), merge_color(c_black, color, 0.5), c_black, false);
			gpu_set_blendmode(bm_normal);

			var width = 9 * dcos(clock * 5);
			draw_triangle_color(crystal_x - width, top, crystal_x + width, top, crystal_x, top - 14, color, c_white, c_white, false);
			draw_triangle_color(crystal_x - width, top, crystal_x + width, top, crystal_x, top + 14, c_white, color, color, false);
		}, {crystal_x: place[0], crystal_y: place[1] - 30, goal_x: place[0], goal_y: place[1] - 30}, function() {
			if (clock % 4 == 0) {
				avo_cherry(crystal_x, crystal_y, random(360), random_range(0.5, 1.5), {scale: 0.25, color: avo_random_color(), harmless: true, dim: 0.7, life: 15});
			}

			//The player leaves a trail of fire
			if (clock % 2 == 0) {
				avo_cherry(AVO_PLAYER.x, AVO_PLAYER.y, random_range(60, 120), random_range(0.5, 2), {scale: 0.4, grow: -0.015, color: choose( #FF5020, #FFA020, #FFE040), harmless: true, dim: 0.5, life: 12});
			}
		});
	};

	chase_goal = function(x, y) {
		if (instance_exists(chase_crystal)) {
			chase_crystal.goal_x = x;
			chase_crystal.goal_y = y;
		}
	};

	//Whoever isn't in this place now gets hit by lightning
	chase_check = function(left, top, right, bottom) {
		avo_shake(6, 10);

		if (AVO_PLAYER.x < left || AVO_PLAYER.x > right || AVO_PLAYER.y < top || AVO_PLAYER.y > bottom) {
			avo_strike( #A0E0FF);
		}
	};

	//The wall on the platform at the top with the blue field, it's also what shoots
	chase_top_begin = function() {
		var wall = instance_create_layer(320, 32, "Blocks", objBlock);
		wall.image_yscale = 2;
		array_push(scene_blocks, wall);

		chase_field = avo_draw(AVO_DEPTH_FRONT, -1, function() {
			var touched = objAvoController.chase_touched;
			light = lerp(light, (touched) ? 0.25 : 0.75 + 0.25 * dsin(clock * 9), 0.2);
			shot = max(shot - 0.1, 0);

			//The part below the field is a dark wall
			draw_rectangle_color(320, 32, 352, 95, #101838, #182450, #182450, #101838, false);
			gpu_set_blendmode(bm_add);

			for (var i = 4; i >= 0; i--) {
				draw_set_alpha(0.16 * light);
				draw_set_color(#3080FF);
				draw_rectangle(320 - i * 4, 32, 338 + i * 2, 66 + i * 3, false);
			}

			draw_set_alpha(shot);
			draw_circle_color(322, 64, 26, #60B0FF, c_black, false);
			gpu_set_blendmode(bm_normal);
			draw_set_alpha(light);
			draw_rectangle_color(320, 32, 330, 66, c_white, #40A0FF, #40A0FF, c_white, false);
		}, {light: 0, shot: 0});
	};

	//Both sides of the way down. It winds to the left and to the right, the first turn is random
	chase_shaft_begin = function() {
		if (array_length(chase_shaft) > 0) {
			return;
		}

		var turn = choose(-1, 1);

		for (var pos = 176; pos < 545; pos += 13) {
			var middle = AVO_SHAFT_X + turn * 17 * dsin((pos - 176) / 200 * 360);

			for (var side = -1; side <= 1; side += 2) {
				var cherry = avo_cherry(middle + side * AVO_SHAFT_HALF, pos, 0, 0, {scale: 0.45, color: (side < 0) ? #FF5060 : #FF9040, glow: 2, fade: 14});
				array_push(chase_shaft, cherry);
			}
		}

		//Closed until the field is touched
		chase_lid = avo_line(264, 162, 312, 162, 5, 0, 0, 0, {scale: 0.5, color: #40A0FF, glow: 2.4, fade: 14});

		//Hangs from the ceiling, so the field can only be reached with a second jump
		array_push(chase_lid, avo_cherry(AVO_SHAFT_X, 38, 0, 0, {scale: 0.55, color: #FF4060, glow: 2, fade: 14}));
		array_push(chase_lid, avo_cherry(AVO_SHAFT_X, 50, 0, 0, {scale: 0.55, color: #FF4060, glow: 2, fade: 14}));
		array_push(chase_lid, avo_cherry(AVO_SHAFT_X, 62, 0, 0, {scale: 0.55, color: #FF4060, glow: 2, fade: 14}));
		array_push(chase_lid, avo_cherry(AVO_SHAFT_X, 74, 0, 0, {scale: 0.55, color: #FF4060, glow: 2, fade: 14}));
	};
	#endregion

	#region Bar 61: a clock around the player, run around its middle before the hand
	timeline.at(avo_bar(61), function() {
		chase_begin();
		chase_rim = avo_ring(AVO_CLOCK_X, AVO_CLOCK_Y, 40, AVO_CLOCK_RADIUS + 8, 0, 0, 0, {scale: 0.5, color: #FFD0D0, glow: 1.6, fade: 12});
		chase_hand = avo_line(AVO_CLOCK_X + 16, AVO_CLOCK_Y, AVO_CLOCK_X + AVO_CLOCK_RADIUS, AVO_CLOCK_Y, 8, 0, 0, 0, {scale: 0.65, color: #FF5050, glow: 2.2, fade: 12});
		avo_orbit(chase_hand, AVO_CLOCK_X, AVO_CLOCK_Y, 0);
	});

	//It ticks on every quarter of a beat, after 12 of them it has gone around and the player is on the left
	timeline.during(avo_bar(61), avo_bar(61, 3) - 0.03, function(progress) {
		chase_begin();

		var ticks = (time - avo_bar(61)) / AVO_SLOT;
		var angle = -30 * (floor(ticks) + min(frac(ticks) * 2, 1));

		for (var i = 0; i < array_length(chase_hand); i++) {
			with (chase_hand[i]) {
				orbit_angle = angle;
			}
		}

		//The crystal is on the other side of the clock
		chase_goal(AVO_CLOCK_X + lengthdir_x(52, angle + 180), AVO_CLOCK_Y + lengthdir_y(30, angle + 180));
	});

	timeline.at(avo_bar(61, 3), function() {
		chase_begin();
		avo_vanish(chase_rim, 8);

		for (var i = 0; i < array_length(chase_hand); i++) {
			with (chase_hand[i]) {
				orbiting = false;
				direction = random(360);
				speed = 3;
				avo_vanish(id, 20);
			}
		}

		avo_shake(6, 10);
		chase_goal(176, 265);
	});

	//They come from the right, so the only way is to the left
	timeline.at(avo_bar(61, 3.5), function() {
		chase_begin();
		avo_line(590, 262, 590, 346, 5, 180, 4.5, 0, {scale: 0.75, color: #FFB040, glow: 2, life: 60});
	});
	#endregion

	#region Bar 62: small cherries fall from the platform above
	timeline.at(avo_bar(62), function() {
		chase_begin();
		chase_gate = avo_line(86, 234, 86, 280, 4, 0, 0, 0, {scale: 0.75, color: #C060FF, glow: 2, fade: 8});
	});

	timeline.beats(avo_bar(62), AVO_SLOT, 11, function(i) {
		chase_begin();

		//They can be seen inside of the platform before they start falling
		avo_cherry(random_range(102, 250), 213, 270, 2.2, {scale: 0.38, color: (i % 2 == 0) ? #FFA040 : #FF5050, glow: 2, fade: 18, delay: 18, area: [96, 200, 256, 290]});
	});

	//The way out on the left opens
	timeline.at(avo_bar(62, 1.5), function() {
		chase_begin();
		chase_goal(64, 200);

		for (var i = 0; i < array_length(chase_gate); i++) {
			avo_fly_to(chase_gate[i], 42 + 15 * i, 296, 4);
		}
	});

	//Then the place closes on the right
	timeline.at(avo_bar(62, 3), function() {
		chase_begin();
		chase_check(32, 100, 274, 290);
		avo_line(266, 234, 266, 280, 4, 0, 0, 0, {scale: 0.75, color: #C060FF, glow: 2, fade: 6, life: 60});
	});

	//And the cherries from the left follow the player up
	timeline.at(avo_frame(5869), function() {
		chase_begin();

		if (array_length(chase_gate) == 0) {
			chase_gate = avo_line(42, 296, 87, 296, 4, 0, 0, 0, {scale: 0.75, color: #C060FF, glow: 2, fade: 6});
		}

		for (var i = 0; i < array_length(chase_gate); i++) {
			avo_fly_to(chase_gate[i], 42 + 15 * i, 206, 11);
		}

		avo_shake(4, 8);
	});
	#endregion

	#region Bar 63: a small circle closes around the player on the next platform
	timeline.during(avo_bar(62, 1.5), avo_bar(64, 2), function() {
		chase_begin();

		if (array_length(chase_circle) == 0) {
			if (AVO_PLAYER.x > 88 && AVO_PLAYER.x < 264 && abs(AVO_PLAYER.y - 183) < 3 && abs(AVO_PLAYER.vspd) < 0.5) {
				var circle_x = clamp(AVO_PLAYER.x + 5, 108, 240);

				//Open at the top on the left, that's the way out
				for (var i = 0; i < 16; i++) {
					var angle = i * 22.5;

					if (abs(angle_difference(angle, 128)) > 42) {
						array_push(chase_circle, avo_cherry(circle_x + lengthdir_x(32, angle), 178 + lengthdir_y(32, angle), 0, 0, {scale: 0.55, color: #40A0FF, glow: 2, fade: 10}));
					}
				}

				avo_orbit(chase_circle, circle_x, 178, 0);

				//On the first tapped beat after half a second
				chase_circle_close = time * AVO_FPS + 23;

				for (var i = 0; i < array_length(global.avo_chase_beats); i++) {
					if (global.avo_chase_beats[i] >= chase_circle_close) {
						chase_circle_close = global.avo_chase_beats[i];
						break;
					}
				}

				chase_goal(70, 110);
				avo_shake(3, 6);
			}
		} else if (chase_circle_close > 0 && time * AVO_FPS >= chase_circle_close) {
			chase_circle_close = 0;
			avo_orbit_radius(chase_circle, 4, 8);

			for (var i = 0; i < array_length(chase_circle); i++) {
				chase_circle[i].life = 9;
			}

			avo_shake(4, 8);
		}
	});

	//Whoever is still below the second platform is too late
	timeline.at(avo_frame(5897), function() {
		chase_begin();
		chase_check(32, 20, 340, 215);
	});
	#endregion

	#region Bar 64: over the top platform to the blue field and down between the cherries
	timeline.during(avo_bar(63, 1.5), avo_bar(65) - 0.03, function() {
		chase_begin();

		var on_top = (AVO_PLAYER.y < 100 && AVO_PLAYER.x > 85);

		if (on_top) {
			chase_shaft_begin();
		}

		if (array_length(chase_shaft) == 0) {
			return;
		}

		//The camera shows the whole way down
		chase_look = min(chase_look + 0.03, 1);
		var part = chase_look * chase_look * (3 - 2 * chase_look);

		if (!dead) {
			cam_fixed = [lerp(cam_x, 288, part), lerp(cam_y, 300, part)];
			avo_zoom(lerp(1.45, 1.1, part));
		}

		if (!chase_jumped) {
			chase_goal((AVO_PLAYER.x < 225) ? 240 : 306, 78);
			chase_jumped = (AVO_PLAYER.x > 260);

			//The last shots would be too close to react
			if (chase_jumped) {
				for (var i = 0; i < array_length(chase_shots); i++) {
					with (chase_shots[i]) {
						if (x > 256) {
							avo_vanish(id, 8);
						}
					}
				}
			}
		} else if (!chase_touched && AVO_PLAYER.x > 307 && AVO_PLAYER.x < 340 && AVO_PLAYER.y < 78) {
			chase_touched = true;
			AVO_PLAYER.jump_left = 0; //No more jumps on the way down
			AVO_PLAYER.vspd = max(AVO_PLAYER.vspd, 0);
			avo_vanish(chase_lid, 6);
			avo_vanish(chase_floor, 10);
			avo_flash(6, #60B0FF);
			avo_shake(8, 14);
			chase_goal(AVO_SHAFT_X, 540);
			avo_ring(316, 56, 18, 6, 0, 5, 0, {scale: 0.45, color: #60B0FF, glow: 2, harmless: true, dim: 0.8, life: 14});
		}
	});

	//Small cherries fly over the top platform until the player jumps off it
	for (var i = 5; i < 20; i++) {
		timeline.at(avo_frame(global.avo_chase_beats[i]), function(index) {
			chase_begin();

			if (chase_jumped || chase_touched) {
				return;
			}

			//Low ones have to be jumped over, the high ones hit whoever jumps too high
			array_push(chase_shots, avo_cherry(318, (index % 4 == 0) ? 85 : random_range(36, 44), 180, 4.5, {scale: 0.45, color: #60C0FF, glow: 2.2}));

			if (instance_exists(chase_field)) {
				chase_field.shot = 1;
			}
		}, i);
	}

	//The last beats: everything on the top is over
	timeline.at(avo_frame(5967), function() {
		chase_begin();

		if (!chase_touched) {
			chase_check(32, 20, 340, 130);
		}
	});

	timeline.at(avo_frame(5978), function() {
		chase_begin();
		avo_line(42, -24, 758, -24, 38, 270, 3.5, 0, {scale: 0.85, color: #FF4040, glow: 2});
		avo_shake(8, 20);
	});

	timeline.at(avo_frame(5991), function() {
		chase_begin();
		avo_shake(6, 10);
	});

	timeline.at(avo_frame(5998), function() {
		chase_begin();

		if (!chase_touched) {
			avo_strike( #A0E0FF);
		}
	});
	#endregion
}
#endregion

#region 2:00.0 - 2:07.4 Inside of an arcade machine: take the bomb and bring it to the boss
//Edges of the screen of the machine
#macro AVO_ARCADE global.avo_arcade
global.avo_arcade = [96, 70, 704, 470];

function avo_part_arcade(timeline) {
	#region Setup
	arcade_walls = [];
	arcade_boss = [];
	arcade_bomb = false; //Does the player have it
	arcade_item = noone;
	arcade_side = 1; //Where the first bone comes from

	arcade_boss_shape = [
		"  #     #  ",
		"   #   #   ",
		"  #######  ",
		" ## ### ## ",
		"###########",
		"# ####### #",
		"# #     # #",
		"   ## ##   "
	];

	arcade_begin = function() {
		if (!avo_scene(65, 2)) {
			return;
		}

		avo_flash(16);
		instance_destroy(objAvoCherry);
		layer_set_visible(AVO_BLOCK_LAYER, false);

		//Walls around the screen
		var area = AVO_ARCADE;
		var walls = [
			[area[0] - 32, area[1] - 32, area[2] + 32, area[1]],
			[area[0] - 32, area[3], area[2] + 32, area[3] + 32],
			[area[0] - 32, area[1], area[0], area[3]],
			[area[2], area[1], area[2] + 32, area[3]]
		];

		for (var i = 0; i < 4; i++) {
			var wall = instance_create_layer(walls[i][0], walls[i][1], "Blocks", objBlock);
			wall.image_xscale = (walls[i][2] - walls[i][0]) / 32;
			wall.image_yscale = (walls[i][3] - walls[i][1]) / 32;
			array_push(arcade_walls, wall);
		}

		avo_draw(AVO_DEPTH_BACK, -1, avo_arcade_draw, {stick: 0});

		//Lines of an old screen
		avo_draw(AVO_DEPTH_FRONT - 5, -1, function() {
			draw_set_alpha(0.16);
			draw_set_color(c_black);

			for (var i = AVO_ARCADE[1]; i < AVO_ARCADE[3]; i += 4) {
				draw_rectangle(AVO_ARCADE[0], i, AVO_ARCADE[2], i + 1, false);
			}

			draw_set_alpha(0.07);
			draw_set_color(c_white);
			var line_y = AVO_ARCADE[1] + (clock * 3) % (AVO_ARCADE[3] - AVO_ARCADE[1] - 30);
			draw_rectangle(AVO_ARCADE[0], line_y, AVO_ARCADE[2], line_y + 30, false);
		});

		//The second half of it, when the song was started there
		var late = (time > avo_bar(67) - 0.03);
		avo_move_player((late) ? 130 : 560, area[3] - 9);
		arcade_bomb = late;

		for (var i = 0; i < array_length(arcade_boss_shape); i++) {
			for (var j = 0; j < string_length(arcade_boss_shape[i]); j++) {
				if (string_char_at(arcade_boss_shape[i], j + 1) == "#") {
					var cherry = avo_cherry(645 + (j - 5) * 9.5, 170 + i * 9.5, 0, 0, {scale: 0.45, color: #60FF60, glow: 1.5});
					cherry.boss_y = cherry.y;
					array_push(arcade_boss, cherry);
				}
			}
		}

		arcade_item = avo_draw(AVO_DEPTH_FRONT, -1, function() {
			draw_set_color(#303040);
			draw_circle(item_x, item_y, 10, false);
			draw_set_color(c_white);
			draw_circle(item_x, item_y, 10, true);
			draw_circle(item_x - 3, item_y - 3, 2, false);
			draw_line_width(item_x + 6, item_y - 7, item_x + 11, item_y - 13, 2);
			draw_set_color((clock % 6 < 3) ? c_yellow : c_red);
			draw_circle(item_x + 12, item_y - 14, 3 + clock % 3, false);

			if (!objAvoController.arcade_bomb) {
				draw_set_alpha(0.5 + 0.5 * dsin(clock * 10));
				draw_set_color(c_yellow);
				draw_circle(item_x, item_y, 20 + clock % 20, true);
			}
		}, {item_x: 130, item_y: area[3] - 14}, function() {
			if (objAvoController.arcade_bomb) {
				item_x = lerp(item_x, AVO_PLAYER.x - 12 * AVO_PLAYER.xscale, 0.3);
				item_y = lerp(item_y, AVO_PLAYER.y - 18, 0.3);
			} else if (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, item_x, item_y) < 26) {
				objAvoController.arcade_bomb = true;
				avo_flash(5, c_yellow);
				audio_play_sound(sndItem, 0, false);
			}
		});
	};

	//Place where 4 cherries come out in the shape of a cross, 3 times and always turned in another way
	arcade_cross = function() {
		var cross_x, cross_y;

		do {
			cross_x = random_range(AVO_ARCADE[0] + 40, 570);
			cross_y = random_range(AVO_ARCADE[1] + 50, AVO_ARCADE[3] - 60);
		} until (point_distance(cross_x, cross_y, AVO_PLAYER.x, AVO_PLAYER.y) > 80);

		avo_draw(AVO_DEPTH_FRONT, 60, function() {
			gpu_set_blendmode(bm_add);
			draw_circle_color(cross_x, cross_y, (26 + 5 * dsin(clock * 16)) * min(clock / 10, life / 10, 1), merge_color(c_black, color, 0.6), c_black, false);
			gpu_set_blendmode(bm_normal);
		}, {cross_x: cross_x, cross_y: cross_y, color: choose( #60E0FF, #FF70E0, #FFE050), count: 0}, function() {
			//They wait for a whole beat and fly on the next 3 halves of it
			if (count < 3 && clock >= 1 + count * AVO_BEAT * AVO_FPS / 2) {
				count++;
				avo_ring(cross_x, cross_y, 4, 13, random(90), 4.5, 0, {scale: 0.6, color: color, glow: 2, fade: 20, delay: 23, area: AVO_ARCADE});
			}
		});
	};

	//Column of cherries that slides over the floor of the screen like a bone, "side" is where it comes from: -1 left, 1 right
	arcade_bone = function(side, count, top = false) {
		var bone_x = (side < 0) ? AVO_ARCADE[0] + 10 : AVO_ARCADE[2] - 10;
		var from = (top) ? AVO_ARCADE[1] + 8 : AVO_ARCADE[3] - 8;
		var to = from + ((top) ? 14 : -14) * (count - 1);
		var opts = {scale: 0.75, color: #FF60A0, glow: 2, fade: 14, delay: 14, area: AVO_ARCADE};
		var dir = (side < 0) ? 0 : 180;
		avo_line(bone_x, from, bone_x, to, count, dir, 5, 0, opts);

		//Its end is wider
		avo_cherry(bone_x - 6, to, dir, 5, opts);
		avo_cherry(bone_x + 6, to, dir, 5, opts);
	};
	#endregion

	#region The boss flies up and down a bit all the time
	timeline.during(avo_bar(65), avo_bar(68, 3) - 0.03, function() {
		arcade_begin();

		for (var i = 0; i < array_length(arcade_boss); i++) {
			with (arcade_boss[i]) {
				y = boss_y + 22 * dsin(other.time * 110);
			}
		}
	});
	#endregion

	#region Bars 65 and 66: crosses, the bomb is on the other side
	timeline.beats(avo_bar(65), AVO_BEAT, 6, function(i) {
		arcade_begin();

		repeat ((i < 2) ? 1 : 2) {
			arcade_cross();
		}

		avo_shake(3, 6);
	});
	#endregion

	#region Bars 67 and 68: bones from both sides, jump over them
	arcade_bones = [
		//Beat, side, cherries, is there one from the top above it. The highest ones need both jumps
		[0, 1, 3, false],
		[1, -1, 3, false],
		[2, 1, 6, true],
		[3, -1, 4, false],
		[3, 1, 3, false],
		[4.5, 1, 7, true],
		[5, -1, 3, false]
	];

	for (var i = 0; i < array_length(arcade_bones); i++) {
		timeline.at(avo_bar(67, arcade_bones[i][0]), function(index) {
			arcade_begin();

			//Everything can be the other way around
			if (index == 0) {
				arcade_side = choose(-1, 1);
			}

			var bone = arcade_bones[index];
			arcade_bone(bone[1] * arcade_side, bone[2]);

			if (bone[3]) {
				arcade_bone(bone[1] * arcade_side, 10, true);
			}

			avo_shake(4, 8);
		}, i);
	}

	//The boss prepares something that can't be avoided
	timeline.at(avo_bar(68), function() {
		arcade_begin();

		avo_draw(AVO_DEPTH_FRONT, 70, function() {
			var part = min(clock / 70, 1);
			gpu_set_blendmode(bm_add);
			draw_circle_color(645, 205, 30 + 110 * part + random(8), merge_color(c_black, #FF3030, part), c_black, false);
			gpu_set_blendmode(bm_normal);
		});
	});

	timeline.at(avo_bar(68, 3), function() {
		arcade_begin();

		if (!arcade_bomb) {
			avo_strike( #FF3030, 645, 205);
			return;
		}

		//The bomb flies to the boss and destroys the whole machine
		instance_destroy(arcade_item);

		for (var i = 0; i < array_length(arcade_boss); i++) {
			with (arcade_boss[i]) {
				harmless = true;
				direction = random(360);
				speed = random_range(3, 10);
				avo_vanish(id, 30);
			}
		}

		repeat (40) {
			avo_cherry(645, 205, random(360), random_range(2, 12), {scale: random_range(0.6, 1.8), color: choose( #FF5020, #FFA020, #FFE040), harmless: true, dim: 0.8, life: 25, glow: 2.5});
		}

		avo_flash(20, #FFE0A0);
		avo_shake(14, 40);
	});
	#endregion
}

///Draws the arcade machine around its screen
function avo_arcade_draw() {
	var left = AVO_ARCADE[0];
	var top = AVO_ARCADE[1];
	var right = AVO_ARCADE[2];
	var bottom = AVO_ARCADE[3];

	//The machine
	draw_rectangle_color(0, 0, room_width, room_height, #0A0814, #0A0814, #1C1030, #1C1030, false);
	draw_set_color(#3A1C6A);
	draw_primitive_begin(pr_trianglefan);
	draw_vertex(50, 0);
	draw_vertex(750, 0);
	draw_vertex(770, 480);
	draw_vertex(800, 608);
	draw_vertex(0, 608);
	draw_vertex(30, 480);
	draw_primitive_end();
	draw_set_color(#20103C);
	draw_rectangle(left - 22, top - 16, right + 22, bottom + 16, false);

	//Title with lights around it
	draw_set_color(#FF3080);
	draw_rectangle(left, 6, right, 48, false);
	draw_set_font(fntMenu2);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_set_color(c_white);
	draw_text_outline(room_width / 2, 27, "I WANNA AVOID THE MACHINE", c_black);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);

	for (var i = 0; i < 30; i++) {
		draw_set_color(((i + clock div 6) % 3 == 0) ? #FFF080 : #803040);
		draw_circle(left + 10 + i * 20.3, 6, 3, false);
		draw_circle(left + 10 + i * 20.3, 48, 3, false);
	}

	//The screen
	draw_rectangle_color(left, top, right, bottom, #061810, #061810, #0A3020, #0A3020, false);
	draw_set_color(#18583C);

	for (var i = left; i <= right; i += 38) {
		draw_line(i, top, i, bottom);
	}

	for (var i = top; i <= bottom; i += 40) {
		draw_line(left, i, right, i);
	}

	//The stick and the buttons do what the player does
	draw_set_color(#2A1450);
	draw_rectangle(0, 492, room_width, 608, false);
	stick = lerp(stick, (is_held(global.controls.right) ? 1 : 0) - (is_held(global.controls.left) ? 1 : 0), 0.3);
	draw_set_color(#101018);
	draw_circle(230, 565, 34, false);
	draw_set_color(#A0A0B0);
	draw_line_width(230, 565, 230 + stick * 28, 518, 9);
	draw_set_color(#FF3030);
	draw_circle(230 + stick * 28, 514, 17, false);
	draw_set_color(#FF9090);
	draw_circle(225 + stick * 28, 509, 5, false);

	var colors = [ #FFD030, #30C0FF, #40FF60, #FF60D0];

	for (var i = 0; i < 4; i++) {
		var pressed = (i == 0 && is_held(global.controls.jump)) || (i == 1 && is_held(global.controls.shoot));
		var button_x = 470 + 62 * i;
		var button_y = 556 - 14 * (i % 2);
		draw_set_color(#101018);
		draw_circle(button_x, button_y + 4, 23, false);
		draw_set_color((pressed) ? c_white : colors[i]);
		draw_circle(button_x, button_y + ((pressed) ? 3 : 0), 19, false);
	}
}
#endregion

#region 2:07.4 - 2:09.3 Short break
function avo_part_break(timeline) {
	break_begin = function() {
		if (!avo_scene(69, 2, "stars")) {
			return;
		}

		for (var i = 0; i < array_length(arcade_walls); i++) {
			instance_destroy(arcade_walls[i]);
		}

		arcade_walls = [];
		avo_flash(20);
		avo_shake(12, 25);

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		//What's left of the machine falls down
		with (objAvoCherry) {
			harmless = true;
			direction = random_range(30, 150);
			speed = random_range(2, 8);
			gravity = 0.3;
			spin = random_range(-5, 5);
		}

		repeat (60) {
			avo_cherry(random_range(96, 704), random_range(70, 470), random_range(40, 140), random_range(1, 6), {scale: random_range(0.4, 1.4), grav: 0.25, color: choose( #3A1C6A, #FF3080, #A0A0B0, #FFD030), harmless: true, dim: 0.8});
		}
	};

	timeline.at(avo_bar(69), function() {
		break_begin();
	});

	timeline.beats(avo_bar(69, 1), AVO_BEAT, 3, function(i) {
		break_begin();
		avo_text(["FINAL", "ROUND", "GO!"][i], AVO_INTRO_X, 220 + 70 * (i % 2), 1.3, 22, [ #FFE040, #FF6040, #40FF80][i], 6);
		avo_shake(8, 12);
	});
}
#endregion

#region 2:09.3 - 2:22.2 Three big cherries
#macro AVO_BIG_RADIUS 125 //Of the triangle

function avo_part_big(timeline) {
	#region Setup
	big = [noone, noone, noone];
	big_colors = [ #FF4040, #FFA030, #FFF040];
	big_chain = [];
	big_angle = 90; //Where the triangle points
	big_triangle = false;

	big_begin = function() {
		if (!avo_scene(70, -1, "tunnel")) {
			return;
		}

		if (started_here) {
			avo_move_player(AVO_INTRO_X, 480);
		}

		avo_vanish(objAvoCherry, 15);
	};

	big_make = function(index) {
		if (!instance_exists(big[index])) {
			var start_x = [110, 690, 400][index];
			big[index] = avo_cherry(start_x, 110, (index == 0) ? -35 : 215, 5.5, {scale: 3.2, color: big_colors[index], glow: 1.8, fade: 12, bounces: -1, area: [32, 32, 768, 576]});
		}
	};

	//Places of the triangle's corners
	big_place = function(index) {
		var dir = big_angle + 120 * index;
		return [AVO_INTRO_X + lengthdir_x(AVO_BIG_RADIUS, dir), AVO_INTRO_Y + lengthdir_y(AVO_BIG_RADIUS, dir)];
	};
	#endregion

	#region Bar 70: very fast fans, then two big cherries that bounce around
	timeline.beats(avo_bar(70), AVO_SLOT * 2, 4, function(i) {
		big_begin();

		var start_x = (i % 2 == 0) ? random_range(60, 250) : random_range(550, 740);
		avo_fan(start_x, 40, 7, avo_aim(start_x, 40), 80, 10, {scale: 0.8, color: avo_rainbow(i), glow: 2});
		avo_shake(5, 6);
	});

	timeline.beats(avo_bar(70, 2), AVO_BEAT, 2, function(i) {
		big_begin();
		big_make(i);
		avo_shake(8, 10);
	});

	timeline.every(avo_bar(70, 2.5), avo_bar(71, 3), 0.11, function(i) {
		big_begin();

		with (big[i % 2]) {
			if (point_distance(x, y, AVO_PLAYER.x, AVO_PLAYER.y) > 90) {
				avo_cherry(x, y, random(360), random_range(2, 4), {scale: 0.65, color: image_blend, grav: 0.04, fade: 5});
			}
		}
	});
	#endregion

	#region Bars 71 to 74: all three make a triangle
	timeline.at(avo_bar(71, 3), function() {
		big_begin();

		for (var i = 0; i < 3; i++) {
			big_make(i);
			var place = big_place(i);
			avo_fly_to(big[i], place[0], place[1], 21, true);
			big[i].bounces = 0;
		}

		avo_shake(6, 10);
	});

	timeline.at(avo_bar(72), function() {
		big_begin();

		for (var i = 0; i < 3; i++) {
			big_make(i);
			big[i].speed = 0;
			big[i].bounces = 0;
		}

		big_triangle = true;

		//Chains between them
		for (var i = 0; i < 27; i++) {
			array_push(big_chain, avo_cherry(AVO_INTRO_X, AVO_INTRO_Y, 0, 0, {scale: 0.45, color: c_white, harmless: true, dim: 0.6, fade: 10}));
		}

		avo_shake(9, 14);
	});

	timeline.during(avo_bar(72), avo_bar(74, 3), function() {
		big_begin();

		//Started in the middle of it
		if (!big_triangle) {
			return;
		}

		//Turns to the player, but slowly
		big_angle += clamp(angle_difference(point_direction(AVO_INTRO_X, AVO_INTRO_Y, AVO_PLAYER.x, AVO_PLAYER.y), big_angle), -1.1, 1.1);

		for (var i = 0; i < 3; i++) {
			var place = big_place(i);
			var next = big_place((i + 1) % 3);

			with (big[i]) {
				x = place[0];
				y = place[1];
				image_xscale = 2.6 + 0.6 * power(1 - frac((other.time - AVO_FIRST_BEAT) / AVO_BEAT), 2);
			}

			for (var j = 0; j < 9; j++) {
				with (big_chain[i * 9 + j]) {
					x = lerp(place[0], next[0], (j + 1) / 10);
					y = lerp(place[1], next[1], (j + 1) / 10);
				}
			}
		}
	});

	//Cherries from outside that fly where the triangle points
	timeline.beats(avo_bar(72), AVO_BEAT / 2, 20, function() {
		big_begin();

		for (var pos = -420 + random(105); pos < 420; pos += 105) {
			var start_x = AVO_INTRO_X + lengthdir_x(520, big_angle + 180) + lengthdir_x(pos, big_angle + 90);
			var start_y = AVO_INTRO_Y + lengthdir_y(520, big_angle + 180) + lengthdir_y(pos, big_angle + 90);
			avo_cherry(start_x, start_y, big_angle, 5.5, {scale: 0.75, color: #FFF080, glow: 2, area: [-400, -400, 1200, 1008], life: 190});
		}
	});

	timeline.beats(avo_bar(72, 2), AVO_BEAT * 2, 3, function(i) {
		big_begin();

		with (big[i]) {
			avo_shape_burst((i % 2 == 0) ? avo_points_circle(12) : avo_points_star(5, 2), x, y, 12, random(360), 3.2, 50, {scale: 0.65, color: image_blend});
		}

		avo_shake(6, 10);
	});

	//Each one explodes into another shape
	timeline.beats(avo_bar(74), AVO_BEAT, 3, function(i) {
		big_begin();

		var shapes = [avo_points_star(5, 2), avo_points_heart(22), avo_points_polygon(3, 5)];

		if (instance_exists(big[i])) {
			avo_shape_burst(shapes[i], big[i].x, big[i].y, 12, random_range(-20, 20), 4.5, 50, {scale: 0.7, color: big_colors[i], glow: 2});
			avo_vanish(big[i], 6);
		}

		for (var j = i * 9; j < min((i + 1) * 9, array_length(big_chain)); j++) {
			avo_vanish(big_chain[j], 10);
		}

		avo_flash(6, big_colors[i]);
		avo_shake(10, 12);
	});
	#endregion

	#region Bars 75 and 76: two flowers that turn against each other, with rings on the beats
	timeline.every(avo_bar(75), avo_bar(76, 3), 0.11, function(i) {
		big_begin();

		if (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, AVO_INTRO_X, AVO_INTRO_Y) > 70) {
			avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 3, 8, i * 9, 3.4, 0, {scale: 0.75, color: #40E0FF, glow: 2});
			avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 3, 8, 60 - i * 9, 3.4, 0, {scale: 0.75, color: #FF50C0, glow: 2});
		}
	});

	timeline.beats(avo_bar(75), AVO_BEAT * 2, 4, function() {
		big_begin();
		avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 14, 8, random(25), 5.5, 0, {scale: 0.9, color: #FFF080, glow: 2});
		avo_shake(8, 12);
	});
	#endregion
}
#endregion

#region 2:22.1 - 2:29.6 Miku shoots across the whole room, then the screen is split into 3 parts and the other two are played
#macro AVO_SPLIT_BAR 76.9375 //The last tapped beat before bar 77, frame 7104
#macro AVO_SPLIT_STEP (AVO_BEAT * 16 / 3) //Seconds for a third of the 4 bars
#macro AVO_SPLIT_WIDTH (736 / 3)

#macro AVO_BOSS_X 660
#macro AVO_BOSS_Y 320 //Where the shots come from
#macro AVO_BOSS_SCALE 1.12
#macro AVO_BOSS_STRIPS 20 //Violet strips on every beat, 3 cherries in each one
#macro AVO_BOSS_STRIP_SPEED 9
#macro AVO_BOSS_APPLES 3 //Big green ones on every beat
#macro AVO_BOSS_PIECES 10 //Cherries that fly out of a big one

function avo_part_split(timeline) {
	#region Setup
	split_now = -1;
	split_area = undefined;
	split_cross = [];
	split_wall = noone;
	split_boss = noone;
	split_apples = [];
	split_pulse = 0;

	split_begin = function(index) {
		var first = avo_scene(AVO_SPLIT_BAR, -1, "miku");

		if (split_now == index) {
			return;
		}

		var before = split_now;
		split_now = index;

		//The first one uses the whole room, but the player can't leave the left part
		if (index == 0) {
			avo_vanish(objAvoCherry, 12);
			avo_flash(10);
			split_area = [32, 32, round(32 + AVO_SPLIT_WIDTH), 576];
			split_wall = instance_create_layer(split_area[2], 32, "Blocks", objBlock);
			split_wall.image_yscale = 544 / 32;
			array_push(scene_blocks, split_wall); //Also removed when the attack starts again
			avo_move_player(32 + AVO_SPLIT_WIDTH / 2, 304);
			avo_small_player(true);
			split_boss = avo_draw(AVO_DEPTH_BACK, -1, avo_boss_draw);
			return;
		}

		if (first || before == 0) {
			//The whole room turns grey, the last part is only noise until it's played
			avo_screen_freeze((first) ? 1 : 12);
			avo_flash(12);

			with (split_wall) {
				instance_destroy();
			}

			with (split_boss) {
				instance_destroy();
			}

			avo_draw(AVO_DEPTH_FRONT - 5, -1, function() {
				for (var i = objAvoController.split_now + 1; i < 3; i++) {
					var left = 32 + AVO_SPLIT_WIDTH * i;
					draw_set_color(#101014);
					draw_rectangle(left, 32, left + AVO_SPLIT_WIDTH, 576, false);

					repeat (170) {
						var spot_x = left + random(AVO_SPLIT_WIDTH - 40);
						var spot_y = 32 + random(540);
						var light = irandom_range(30, 120);
						draw_set_color(make_color_rgb(light, light, light + 10));
						draw_rectangle(spot_x, spot_y, spot_x + random(40), spot_y + 3, false);
					}

					draw_set_color(c_white);
					draw_set_font(fntTitle);
					draw_set_halign(fa_center);
					draw_set_valign(fa_middle);
					draw_text_outline(left + AVO_SPLIT_WIDTH / 2 + random_range(-2, 2), 304 + random_range(-2, 2), string(i + 1), c_black);
					draw_set_halign(fa_left);
					draw_set_valign(fa_top);
				}
			});
		} else {
			avo_screen_freeze_panel(12);
		}

		instance_destroy(objAvoCherry);

		var left = round(32 + AVO_SPLIT_WIDTH * index);
		var middle = left + AVO_SPLIT_WIDTH / 2;
		split_area = avo_screen_panel(left, round(left + AVO_SPLIT_WIDTH), ["room", "fall", "room"][index]);
		avo_shake(8, 12);
		avo_move_player(middle, (index == 1) ? 460 : 480);

		if (index == 1) {
			//Cross that turns in the middle
			for (var i = 0; i < 4; i++) {
				split_cross = array_concat(split_cross, avo_line(middle + lengthdir_x(14, 90 * i), 304 + lengthdir_y(14, 90 * i), middle + lengthdir_x(84, 90 * i), 304 + lengthdir_y(84, 90 * i), 5, 0, 0, 0, {scale: 0.75, color: #FF60A0, glow: 2, fade: 12}));
			}

			avo_orbit(split_cross, middle, 304, 2.4);
		}

		avo_small_player(index == 2);
	};

	//The big green ones burst into small ones that fly everywhere
	split_burst = function() {
		for (var i = 0; i < array_length(split_apples); i++) {
			with (split_apples[i]) {
				for (var j = 0; j < AVO_BOSS_PIECES; j++) {
					avo_cherry(x, y, 360 / AVO_BOSS_PIECES * j + random_range(-14, 14), random_range(5.5, 8.5), {scale: 0.8, color: #38E878, glow: 2});
				}

				instance_destroy();
			}
		}

		split_apples = [];
	};
	#endregion

	#region 1: Miku comes in from the right and shoots, the violet strips and the green ones follow the 8 tapped beats (frames 7156 - 7237)
	timeline.at(avo_bar(AVO_SPLIT_BAR), function() {
		split_begin(0);
	});

	timeline.beats(avo_bar(77, 2), AVO_BEAT / 2, 8, function() {
		split_begin(0);
		split_burst();
		split_pulse = 1;

		var turn = random(360);

		for (var i = 0; i < AVO_BOSS_STRIPS; i++) {
			var dir = turn + 360 / AVO_BOSS_STRIPS * i;

			for (var j = 0; j < 3; j++) {
				var dist = 12 + 18 * j;
				avo_cherry(AVO_BOSS_X + lengthdir_x(dist, dir), AVO_BOSS_Y + lengthdir_y(dist, dir), dir, AVO_BOSS_STRIP_SPEED, {scale: 0.75, color: #9A4CFF, glow: 2});
			}
		}

		//They grow until the next beat
		repeat (AVO_BOSS_APPLES) {
			array_push(split_apples, avo_cherry(AVO_BOSS_X + random_range(-90, 80), AVO_BOSS_Y + random_range(-50, 130), random(360), 1.2, {scale: 0.6, grow: 0.15, color: #28C860, glow: 1.6}));
		}
	});

	timeline.at(avo_bar(78, 2), function() {
		split_begin(0);
		split_burst();
	});

	//A red fountain upside down: from the top of the player's part to the bottom, it spreads a bit to the sides
	timeline.every(avo_bar(77, 2), avo_bar(78, 2.5), 0.06, function() {
		split_begin(0);
		var side = random_range(-2.3, 2.3);
		var down = random_range(2, 4);
		avo_cherry((split_area[0] + split_area[2]) / 2 + random_range(-6, 6), split_area[1], point_direction(0, 0, side, down), point_distance(0, 0, side, down), {scale: 0.75, color: #FF3C48, glow: 2, grav: 0.15, area: split_area});
	});
	#endregion

	timeline.at(avo_bar(78, 3), function() {
		split_begin(1);
	});

	timeline.at(avo_bar(77) + AVO_SPLIT_STEP * 2, function() {
		split_begin(2);
	});

	#region 2: rings around the turning cross
	timeline.beats(avo_bar(79), AVO_BEAT, 3, function() {
		split_begin(1);
		var middle = (split_area[0] + split_area[2]) / 2;
		avo_ring(middle, 304, 10, 4, random(36), 3.2, 0, {scale: 0.65, color: #80E0FF, glow: 2, curve: choose(-0.6, 0.6), area: split_area, life: 110});
		avo_shake(5, 8);
	});
	#endregion

	#region 3: the player is only a dot, but there are a lot more cherries
	timeline.every(avo_bar(77) + AVO_SPLIT_STEP * 2 + 0.2, avo_bar(AVO_ENDING_BAR) - 0.15, 0.09, function(i) {
		split_begin(2);
		var middle = (split_area[0] + split_area[2]) / 2;
		avo_ring(middle + 60 * dsin(i * 11), 130, 5, 4, i * 17, 3.6, 0, {scale: 0.45, color: avo_rainbow(i / 3), area: split_area});
	});
	#endregion
}

///Miku of the first part, drawn behind the player
function avo_boss_draw() {
	var song_time = objAvoController.time;
	var start = avo_bar(AVO_SPLIT_BAR);
	var pulse = objAvoController.split_pulse;
	objAvoController.split_pulse = max(pulse - 0.09, 0);

	//Darker than the background of attack 19, a bit brighter on every beat
	draw_set_color(c_black);
	draw_set_alpha(0.62 - 0.16 * pulse);
	draw_rectangle(0, 0, room_width, room_height, false);
	draw_set_alpha(1);

	//The part for the player
	var right = 32 + AVO_SPLIT_WIDTH;
	draw_rectangle_color(32, 32, right, 576, #101C2C, #182C40, #182C40, #101C2C, false);
	gpu_set_blendmode(bm_add);
	draw_rectangle_color(right - 26, 32, right, 576, c_black, #1C6C70, #1C6C70, c_black, false);
	draw_rectangle_color(right, 32, right + 26, 576, #1C6C70, c_black, c_black, #1C6C70, false);
	gpu_set_blendmode(bm_normal);
	draw_set_color(merge_color( #40D8D0, c_white, pulse));
	draw_line_width(right, 32, right, 576, 3);
	draw_set_color(c_white);

	//She slides in quickly and slows down, a few pictures stay behind her while she's fast
	var glide = function(song_time, start) {
		return AVO_BOSS_X + 320 * power(1 - clamp((song_time - start) / 0.9, 0, 1), 3);
	};

	var boss_x = glide(song_time, start);
	var boss_y = 320 + 4 * dsin(clock * 2);
	var size = AVO_BOSS_SCALE * (1 + 0.025 * pulse);
	gpu_set_blendmode(bm_add);
	draw_circle_color(boss_x, AVO_BOSS_Y, 250 + 30 * pulse, merge_color(c_black, #20C8B8, 0.3 + 0.25 * pulse), c_black, false);
	gpu_set_blendmode(bm_normal);

	for (var i = 3; i >= 1; i--) {
		var ghost_x = glide(song_time - 0.05 * i, start);

		if (ghost_x - boss_x > 3) {
			draw_sprite_ext(sprAvoMikuBoss, 0, ghost_x, boss_y, size, size, 0, #60FFF0, 0.4 - 0.1 * i);
		}
	}

	draw_sprite_ext(sprAvoMikuBoss, 0, boss_x, boss_y, size, size, 0, c_white, 1);
}
#endregion

#region 2:30.6 - the end Very fast shapes, then the screen gets white
#macro AVO_ENDING_BAR 81.5625 //7 beats before the last tapped one, frame 7531

function avo_part_ending(timeline) {
	#region Setup
	ending_shapes = array_shuffle([avo_points_circle(14), avo_points_polygon(3, 5), avo_points_polygon(4, 4), avo_points_polygon(5, 3), avo_points_star(5, 2), avo_points_heart(18), avo_points_star(4, 2)]);
	ending_white = 0;

	ending_begin = function() {
		if (!avo_scene(AVO_ENDING_BAR, -1, "tunnel")) {
			return;
		}

		instance_destroy(objAvoCherry);
		avo_flash(4);
		avo_move_player(AVO_INTRO_X, 567);

		avo_draw(AVO_DEPTH_FRONT - 15, -1, function() {
			white = approach(white, objAvoController.ending_white, 0.025);
			draw_set_alpha(white);
			draw_rectangle(-50, -50, room_width + 50, room_height + 50, false);
		}, {white: 0});
	};
	#endregion

	#region The player gets here together with the first shape, 6 more follow on the last tapped beats (frames 7531 - 7566)
	timeline.beats(avo_bar(AVO_ENDING_BAR), AVO_SLOT, 7, function(i) {
		ending_begin();

		var shape_x, shape_y;

		do {
			shape_x = random_range(90, 710);
			shape_y = random_range(70, 270); //Only in the upper half, the player starts at the bottom
		} until (point_distance(shape_x, shape_y, AVO_PLAYER.x, AVO_PLAYER.y) > 220);

		avo_shape_burst(ending_shapes[i], shape_x, shape_y, 24, random(360), random_range(16, 20), 0, {color: avo_rainbow(i), glow: 2});
		avo_shake(6 + i, 10);
	});

	//The shapes are gone by then
	timeline.at(avo_bar(82, 1), function() {
		ending_begin();
		ending_white = 1;
		avo_vanish(objAvoCherry, 30);
		avo_shake(14, 40);
	});

	timeline.at(avo_bar(82, 3), function() {
		ending_begin();

		avo_draw(AVO_DEPTH_FRONT - 30, -1, function() {
			draw_set_alpha(min(clock / 40, 1));
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			draw_set_font(fntTitle);
			draw_set_color(make_color_hsv((clock * 1.5) % 256, 200, 220));
			draw_text(AVO_INTRO_X, 230 + 6 * dsin(clock * 3), "YOU DID IT!");
			draw_set_font(fntMenu);
			draw_set_color(#303040);
			draw_text(AVO_INTRO_X, 320, $"Deaths: {global.deaths}");
			draw_text(AVO_INTRO_X, 375, "Thanks for playing!");
			draw_set_halign(fa_left);
			draw_set_valign(fa_top);
		});
	});
	#endregion
}
#endregion
