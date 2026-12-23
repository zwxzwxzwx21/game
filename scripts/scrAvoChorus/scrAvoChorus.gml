///Attacks from 0:53 to 1:23, the list of them is at the top of scrAvoAttacks

#region 0:53.4 - 0:57.3 Platform in the middle with a big cherry above it, everything happens on the words of the song
#macro AVO_PRE_Y 340 //Top of the platform
#macro AVO_PRE_HALF 144 //Half of its width
#macro AVO_PRE_PIECE 12 //The platform is made of pieces this wide, the yellow cherries break them
#macro AVO_PRE_START 2669 //Frame when the platform appears, it's still behind the black squares
//Frames tapped in the rhythm of the song, see the comments at the attacks
#macro AVO_PRE_BOOM 2691 //The half of the circle has its full size on 2703
#macro AVO_PRE_LOWER 2720
#macro AVO_PRE_RED 2736
#macro AVO_PRE_BLUE 2748
#macro AVO_PRE_GROW 2750
#macro AVO_PRE_PEAK 2766
#macro AVO_PRE_YELLOW [2772, 2777, 2783, 2789, 2795] //From the edges to the middle
#macro AVO_PRE_FILL [2800, 2806, 2812, 2818, 2824] //From the middle to the edges
#macro AVO_PRE_HOP 2835
#macro AVO_PRE_LAND 2853
#macro AVO_PRE_ZOOM 1.9 //The camera stands still, who leaves its view dies
#macro AVO_PRE_CAMERA_Y 305
#macro AVO_PRE_RADIUS 160 //The circle is a bit bigger than the platform
#macro AVO_PRE_SMALL 34 //The small circle, there is no place for the player inside

function avo_part_pre(timeline) {
	#region Setup
	pre_ball = noone;
	pre_circle = array_create(48, noone); //The first one is on the right, then they go around through the top
	pre_grown = [];
	pre_stuck = []; //Yellow cherries on the platform
	pre_pieces = [];
	pre_light = noone;

	pre_begin = function() {
		if (!avo_scene(29, 2, "halo")) {
			return;
		}

		avo_squares(1, 1, 9);
		instance_destroy(objAvoCherry);

		for (var x1 = AVO_INTRO_X - AVO_PRE_HALF; x1 < AVO_INTRO_X + AVO_PRE_HALF; x1 += AVO_PRE_PIECE) {
			array_push(pre_pieces, avo_platform(x1, x1 + AVO_PRE_PIECE, AVO_PRE_Y, #90C8FF, true));
		}

		avo_camera_fix(AVO_INTRO_X, AVO_PRE_CAMERA_Y, AVO_PRE_ZOOM);

		//Close to one of the edges, there is only a moment to get off the platform
		avo_move_player(AVO_INTRO_X + choose(-1, 1) * (AVO_PRE_HALF - 30), AVO_PRE_Y - 9);
		pre_ball = avo_cherry(AVO_INTRO_X, 130, 0, 0, {scale: 2.4, color: #FF6060, glow: 2, fade: 8});
		pre_light = avo_light( #90C8FF, [AVO_INTRO_X - AVO_PRE_HALF, AVO_PRE_Y, AVO_INTRO_X + AVO_PRE_HALF, AVO_PRE_Y + 12], [5, 9, 14, 18], 0.5);
	};

	//3 red ones and 3 blue ones in turns, in the middle of the left and the right side they are red
	pre_is_red = function(index) {
		return ((index + 1) % 6 < 3);
	};

	//Falls from the top of the view and stays on the platform
	pre_drop = function(x) {
		var cherry = avo_cherry(x, AVO_PRE_Y - 138, 0, 0, {scale: 0.65, color: c_yellow, glow: 2});
		avo_fly_to(cherry, x, AVO_PRE_Y - 7, 11);
		cherry.pre_landed = false;
		array_push(pre_stuck, cherry);
	};

	///The pieces of the platform under a place break off and fall down, there is nothing to stand on anymore
	pre_break = function(x) {
		for (var i = array_length(pre_pieces) - 1; i >= 0; i--) {
			var middle = AVO_INTRO_X;

			if (instance_exists(pre_pieces[i])) {
				middle = pre_pieces[i].x + AVO_PRE_PIECE / 2;

				if (abs(middle - x) > 8) {
					continue;
				}

				instance_destroy(pre_pieces[i]);

				repeat (3) {
					avo_draw(layer_get_depth(AVO_BLOCK_LAYER) - 12, 32, function() {
						vspd += 0.35;
						piece_x += hspd;
						piece_y += vspd;
						draw_set_color(merge_color( #90C8FF, c_white, 0.4));
						draw_set_alpha(1 - clock / 32);
						draw_primitive_begin(pr_trianglefan);

						for (var i = 0; i < 4; i++) {
							draw_vertex(piece_x + lengthdir_x(piece_size, 90 * i + turn * clock), piece_y + lengthdir_y(piece_size, 90 * i + turn * clock));
						}

						draw_primitive_end();
					}, {piece_x: middle + random_range(-4, 4), piece_y: AVO_PRE_Y + random_range(2, 10), piece_size: random_range(2.5, 5), hspd: random_range(-1.6, 1.6), vspd: random_range(-2.5, 0.5), turn: random_range(-14, 14)});
				}
			}

			array_delete(pre_pieces, i, 1);
		}

		//The light gets smaller together with it
		if (instance_exists(pre_light)) {
			if (array_length(pre_pieces) == 0) {
				pre_light.area = undefined;
			} else {
				pre_light.area = [pre_pieces[0].x, AVO_PRE_Y, pre_pieces[array_length(pre_pieces) - 1].x + AVO_PRE_PIECE, AVO_PRE_Y + 12];
			}
		}
	};
	#endregion

	#region The big cherry falls on the platform and explodes into a half of a circle, the player has to jump off
	timeline.during(avo_frame(AVO_PRE_START), avo_frame(AVO_PRE_BOOM) - 0.01, function() {
		pre_begin();

		with (pre_ball) {
			y = 130 + 0.6 * sqr(max(other.time * AVO_FPS - AVO_PRE_START - 5, 0));
		}
	});

	timeline.at(avo_frame(AVO_PRE_BOOM), function() {
		pre_begin();
		instance_destroy(pre_ball);

		for (var i = 0; i <= 24; i++) {
			pre_circle[i] = avo_cherry(AVO_INTRO_X + lengthdir_x(4, 7.5 * i), AVO_PRE_Y - 6 + lengthdir_y(4, 7.5 * i), 0, 0, {scale: 0.8, color: #FF6060, glow: 2});
			avo_orbit([pre_circle[i]], AVO_INTRO_X, AVO_PRE_Y - 6, 0, AVO_PRE_RADIUS, 12);
		}

		avo_shake(10, 14);
	});
	#endregion

	#region Every cherry sends another one to the other side, so it's a whole circle
	timeline.at(avo_frame(AVO_PRE_LOWER), function() {
		pre_begin();

		for (var i = 1; i < 24; i++) {
			var dir = 7.5 * i;
			pre_circle[i + 24] = avo_cherry(AVO_INTRO_X + lengthdir_x(AVO_PRE_RADIUS, dir), AVO_PRE_Y - 6 + lengthdir_y(AVO_PRE_RADIUS, dir), 0, 0, {scale: 0.8, color: #FF6060, glow: 2});
			avo_fly_to(pre_circle[i + 24], AVO_INTRO_X - lengthdir_x(AVO_PRE_RADIUS, dir), AVO_PRE_Y - 6 - lengthdir_y(AVO_PRE_RADIUS, dir), 10);
		}

		avo_shake(6, 10);
	});

	//Meanwhile all of them go through the rainbow and end red or blue, so it's clear which ones are going to leave
	timeline.during(avo_frame(AVO_PRE_LOWER), avo_frame(AVO_PRE_LOWER + 12), function(progress) {
		pre_begin();

		for (var i = 0; i < 48; i++) {
			with (pre_circle[i]) {
				image_blend = merge_color(avo_rainbow_smooth(i / 48 * 14 + progress * 9), other.pre_is_red(i) ? #FF3030 : #40A0FF, clamp(progress * 2 - 1, 0, 1));
				glow = 3;
			}
		}
	});
	#endregion

	#region The red ones fly away, that's the way back to the platform. The blue ones make a small circle in its middle
	timeline.at(avo_frame(AVO_PRE_RED), function() {
		pre_begin();

		for (var i = 0; i < 48; i++) {
			if (pre_is_red(i)) {
				with (pre_circle[i]) {
					orbiting = false;
					direction = 7.5 * i;
					speed = 6;
					avo_cherry_options({accel: 2.4, speed_max: 36});
				}
			}
		}

		avo_shake(6, 10);
	});

	//They are there exactly on the word
	timeline.at(avo_frame(AVO_PRE_BLUE - 9), function() {
		pre_begin();

		for (var i = 0; i < 48; i++) {
			if (!pre_is_red(i)) {
				avo_fly_to(pre_circle[i], AVO_INTRO_X + lengthdir_x(AVO_PRE_SMALL, 7.5 * i), AVO_PRE_Y - 6 + lengthdir_y(AVO_PRE_SMALL, 7.5 * i), 9);
			}
		}

		avo_shake(6, 10);
	});

	//The small circle grows exactly to the edges of the platform
	timeline.at(avo_frame(AVO_PRE_GROW), function() {
		pre_begin();

		for (var i = 0; i < 48; i++) {
			if (!pre_is_red(i)) {
				instance_destroy(pre_circle[i]);
			}
		}

		pre_grown = avo_ring(AVO_INTRO_X, AVO_PRE_Y - 6, 48, AVO_PRE_SMALL, 0, 0, 0, {scale: 0.8, color: #40A0FF, glow: 2.5});
		avo_orbit(pre_grown, AVO_INTRO_X, AVO_PRE_Y - 6, 0, AVO_PRE_HALF, AVO_PRE_PEAK - AVO_PRE_GROW);
		avo_shake(8, 12);
	});

	timeline.at(avo_frame(AVO_PRE_PEAK), function() {
		pre_begin();
		avo_vanish(pre_grown, 8);
		avo_shake(6, 8);
	});
	#endregion

	#region Nobody can leave the view. Next to the platform cherries fall all the time when the yellow attack starts
	timeline.during(avo_frame(AVO_PRE_START), avo_bar(31) - 0.03, function() {
		pre_begin();

		if (avo_camera_left()) {
			avo_strike( #FF6060);
		}

		//Yellow cherries that have just landed
		for (var i = 0; i < array_length(pre_stuck); i++) {
			var cherry = pre_stuck[i];

			if (instance_exists(cherry) && !cherry.pre_landed && cherry.move_steps <= 0) {
				cherry.pre_landed = true;
				pre_break(cherry.x);
			}
		}
	});

	timeline.every(avo_frame(AVO_PRE_YELLOW[0] - 4), avo_frame(AVO_PRE_LAND), 0.08, function(i) {
		pre_begin();

		for (var side = -1; side <= 1; side += 2) {
			for (var j = 0; j < 3; j++) {
				avo_cherry(AVO_INTRO_X + side * (163 + 20 * j), 140 + 12 * (j % 2), 270, 8, {scale: 0.65, color: #FFA030, glow: 2});
			}
		}
	});
	#endregion

	#region Yellow cherries fall on the platform from its edges to the middle, then from the middle to the edges, and break it
	for (var i = 0; i < 5; i++) {
		timeline.at(avo_frame(AVO_PRE_YELLOW[i]), function(i) {
			pre_begin();
			pre_drop(AVO_INTRO_X - 144 + 15 * i);
			pre_drop(AVO_INTRO_X + 144 - 15 * i);
			avo_shake(2, 5);
		}, i);

		timeline.at(avo_frame(AVO_PRE_FILL[i]), function(i) {
			pre_begin();

			//2 next to each other on both sides. They push the player to the outside, the place in the air between
			//the edge of the platform and the orange cherries stays free
			for (var side = -1; side <= 1; side += 2) {
				pre_drop(AVO_INTRO_X + side * (8.5 + 24.5 * i));
				pre_drop(AVO_INTRO_X + side * (19.5 + 24.5 * i));
			}

			avo_shake(3, 5);
		}, i);
	}
	#endregion

	#region All of them jump up, the ones in the middle the highest. They land together and break up. The platform is gone, the player falls
	timeline.at(avo_frame(AVO_PRE_HOP), function() {
		pre_begin();

		var steps = AVO_PRE_LAND - AVO_PRE_HOP;

		for (var i = 0; i < array_length(pre_stuck); i++) {
			with (pre_stuck[i]) {
				//Different heights, but the same time in the air
				var height = lerp(64, 20, abs(x - AVO_INTRO_X) / AVO_PRE_HALF);
				move_steps = 0;
				vspeed = -4 * height / steps;
				gravity = 8 * height / sqr(steps);
			}
		}

		avo_shake(6, 10);
	});

	timeline.at(avo_frame(AVO_PRE_LAND), function() {
		pre_begin();
		avo_evaporate();
		avo_shake(8, 12);
	});
	#endregion
}
#endregion

#region 0:57.3 - 1:01.0 A circle follows the player, then its cherries fly through the middle one by one
#macro AVO_SHELL_RADIUS 90
#macro AVO_SHELL_TURN 3 //Degrees per step
#macro AVO_SHELL_ZOOM 2 //The camera follows the player
#macro AVO_SHELL_WAVE 54 //Cherries jump out of all 4 walls, that's the furthest they can get, in pixels
#macro AVO_SHELL_WAVE_COUNT 0.011 //How many of them appear in every step for a pixel of a wall
#macro AVO_SHELL_WAVE_GRAV 0.3
#macro AVO_SHELL_WAVE_MARGIN 130 //They are also made this far outside of the view, so there are always some when it gets there
#macro AVO_SHELL_COUNT 20
#macro AVO_SHELL_WAY 4 //This many cherries make the way out
//Frames tapped in the rhythm of the song for both circles: "start" it appears, "shots" it shoots, "solid" it can kill and opens,
//"after" what's left of it shoots, "burst" the middle explodes
#macro AVO_SHELL_RHYTHM global.avo_shell_rhythm
global.avo_shell_rhythm = [
	{start: 2864, shots: [2880, 2892], solid: 2904, after: [2921, 2932], burst: 2943},
	{start: 2956, shots: [2962, 2973, 2979, 2991, 2997], solid: 3008, after: [3014, 3025], burst: 3036}
];

function avo_part_shell(timeline) {
	#region Setup
	shell_ring = [];
	shell_first = 0;
	shell_turn = choose(-1, 1);

	//The cherries of the circle in the order in which they leave it
	shell_get = function(index) {
		//The song was started in the middle of it
		if (array_length(shell_ring) == 0) {
			return noone;
		}

		return shell_ring[(shell_first + shell_turn * index + AVO_SHELL_COUNT) % AVO_SHELL_COUNT];
	};

	//This many random cherries of the circle shoot, but not the ones next to the player
	shell_shoot = function(count) {
		for (var tries = 0; tries < 100 && count > 0 && array_length(shell_ring) > 0; tries++) {
			var spot = shell_ring[irandom(array_length(shell_ring) - 1)];

			if (instance_exists(spot) && point_distance(spot.x, spot.y, AVO_PLAYER.x, AVO_PLAYER.y) > 70) {
				avo_cherry(spot.x, spot.y, random(360), random_range(2, 3.5), {scale: 0.6, color: #F0A0FF, fade: 8, glow: 2});
				count--;
			}
		}

		avo_shake(3, 6);
	};

	//Watery cherries jump out from behind the walls of the room and fall back, like the bubbles of the first attacks
	shell_wave_clock = 0;

	shell_waves_step = function() {
		shell_wave_clock++;

		//Only around the view, for all walls there would be too many of them
		var view = view_camera[0];
		var left = max(camera_get_view_x(view) - AVO_SHELL_WAVE_MARGIN, 0);
		var top = max(camera_get_view_y(view) - AVO_SHELL_WAVE_MARGIN, 0);
		var right = min(camera_get_view_x(view) + camera_get_view_width(view) + AVO_SHELL_WAVE_MARGIN, room_width);
		var bottom = min(camera_get_view_y(view) + camera_get_view_height(view) + AVO_SHELL_WAVE_MARGIN, room_height);

		if (right >= room_width) { shell_waves_jump(room_width + 14, undefined, top, bottom, 180); }
		if (top <= 0) { shell_waves_jump(undefined, -14, left, right, 270); }
		if (left <= 0) { shell_waves_jump(-14, undefined, top, bottom, 0); }
		if (bottom >= room_height) { shell_waves_jump(undefined, room_height + 14, left, right, 90); }

		//Bright when they jump, then darker and darker
		with (objAvoCherry) {
			if (sprite_index == sprAvoBubbleViolet) {
				var rising = speed * dcos(angle_difference(direction, gravity_direction + 180));
				image_index = clamp((5 - rising) * 0.7, 0, 6);
			}
		}
	};

	//One of the walls between the two places, "dir" is the way to the middle of the room. The missing position is random
	shell_waves_jump = function(wall_x, wall_y, from, to, dir) {
		var count = (to - from) * AVO_SHELL_WAVE_COUNT;

		repeat (floor(count) + (random(1) < frac(count))) {
			var pos = random_range(from, to);

			//The highest ones make a wave that goes along the wall. They also have to get through the wall
			var height = AVO_SHELL_WAVE * random_range(0.4, 1) * (0.78 + 0.22 * dsin(pos * 2.6 + shell_wave_clock * 5));
			var jump = sqrt(2 * AVO_SHELL_WAVE_GRAV * (height + 46));

			var cherry = avo_cherry(wall_x ?? pos, wall_y ?? pos, dir, jump, {grav: AVO_SHELL_WAVE_GRAV, grav_dir: dir + 180, trail: 0, glow: 1.8, tint: #1A0C34, sprite: sprAvoBubbleViolet, life: ceil(2 * jump / AVO_SHELL_WAVE_GRAV)});
			cherry.depth += 1; //Behind the circle
		}
	};

	shell_begin = function() {
		if (avo_scene(31, -1, "vortex")) {
			avo_vanish(objAvoCherry, 15);
			avo_zoom(AVO_SHELL_ZOOM);
			shell_wave_clock = 0;

			if (started_here) {
				avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
			}

			avo_light( #80F0FF);
		}
	};
	#endregion

	timeline.during(avo_bar(31), avo_bar(33) - 0.03, function() {
		shell_begin();
		shell_waves_step();
	});

	for (var round_index = 0; round_index < 2; round_index++) {
		var rhythm = AVO_SHELL_RHYTHM[round_index];

		#region It follows the player and can't kill yet
		timeline.at((round_index == 0) ? avo_bar(31) : avo_frame(rhythm.start), function(steps) {
			shell_begin();
			shell_turn *= -1;
			shell_first = irandom(AVO_SHELL_COUNT - 1);

			//The way out is on the left or on the right when it stops
			var gap = 360 / AVO_SHELL_COUNT;
			var angle = choose(0, 180) + random_range(-40, 40) - gap * (shell_first + shell_turn * (AVO_SHELL_WAY - 1) / 2) - AVO_SHELL_TURN * steps;
			shell_ring = avo_ring(AVO_PLAYER.x, AVO_PLAYER.y, AVO_SHELL_COUNT, AVO_SHELL_RADIUS * 2.5, angle, 0, 0, {scale: 0.9, color: #B050FF, harmless: true, dim: 0.55, glow: 1.5});
			avo_orbit(shell_ring, AVO_PLAYER.x, AVO_PLAYER.y, AVO_SHELL_TURN, AVO_SHELL_RADIUS, 14);

			//The way out has another color from the start
			for (var i = 0; i < AVO_SHELL_WAY; i++) {
				shell_get(i).image_blend = c_white;
			}
		}, rhythm.solid - rhythm.start);

		timeline.during((round_index == 0) ? avo_bar(31) : avo_frame(rhythm.start), avo_frame(rhythm.solid), function() {
			shell_begin();
			avo_orbit_move(shell_ring, AVO_PLAYER.x, AVO_PLAYER.y);
		});

		for (var i = 0; i < array_length(rhythm.shots); i++) {
			timeline.at(avo_frame(rhythm.shots[i]), function(count) {
				shell_begin();
				shell_shoot(count);
			}, (round_index == 0) ? 5 : 3);
		}
		#endregion

		#region It gets solid, the way out opens and the rest flies to the middle
		timeline.at(avo_frame(rhythm.solid), function() {
			shell_begin();

			for (var i = 0; i < array_length(shell_ring); i++) {
				with (shell_ring[i]) {
					harmless = false;
					orbit_turn = 0;
					orbit_turn_goal = 0;
					glow = 2.5;
					image_blend = #E040FF;
				}
			}

			for (var i = 0; i < AVO_SHELL_WAY; i++) {
				avo_orbit_release([shell_get(i)], 14, 14);
			}

			avo_flash(6, #B050FF);
			avo_shake(8, 12);
		});

		for (var i = AVO_SHELL_WAY; i < AVO_SHELL_COUNT; i++) {
			timeline.at(avo_frame(rhythm.solid + 10) + (i - AVO_SHELL_WAY) * 0.044, function(i) {
				shell_begin();

				with (shell_get(i)) {
					if (orbiting) {
						orbiting = false;
						direction = orbit_angle + 180;
						speed = 5; //Through the middle and out on the other side, faster and faster
						avo_cherry_options({accel: 0.22, speed_max: 12});
						image_xscale = 0.7;
						image_yscale = 0.7;
					}
				}
			}, i);
		}

		for (var i = 0; i < 2; i++) {
			timeline.at(avo_frame(rhythm.after[i]), function() {
				shell_begin();
				shell_shoot(3);
			});
		}

		//Staying inside isn't an option
		timeline.at(avo_frame(rhythm.burst), function() {
			shell_begin();

			if (array_length(shell_ring) > 0 && instance_exists(shell_ring[0])) {
				avo_ring(shell_ring[0].orbit_x, shell_ring[0].orbit_y, 10, 4, random(360), 6, 0, {scale: 0.7, color: #F0A0FF, glow: 2});
			}
		});
		#endregion
	}
}
#endregion

#region 1:01.0 - 1:06.5 The platforms from the beginning and Miku, an arrow shows which spot to get to before the next bar
#macro AVO_SPOT_RADIUS 40
#macro AVO_SPOT_NEAR 35 //The next spot is chosen only from the ones that are this many steps away, nothing closer...
#macro AVO_SPOT_FAR 59 //...and nothing further. There are 92 steps for every spot
#macro AVO_SPOT_WAIT 14 //Steps before the first arrow, the player is still appearing
#macro AVO_SPOT_ZOOM 3.5
#macro AVO_PELLETS 62 //The most of them in the room
#macro AVO_PELLET_GAP 58 //They are never closer to each other

//The first 10 are on the platforms on the left, the next 8 on the right ones, the last 4 between them
#macro AVO_SPOTS global.avo_spots
global.avo_spots = [[120, 76], [232, 76], [120, 172], [232, 172], [120, 268], [232, 268], [120, 364], [232, 364], [120, 460], [232, 460], [344, 76], [456, 76], [344, 204], [456, 204], [344, 332], [456, 332], [344, 460], [456, 460], [288, 200], [288, 270], [288, 358], [288, 460]];

//Steps that the fastest way to every spot takes, 999 is too far. The first row is from the place where the player starts,
//the rest from every spot. Calculated with the real jumps, so they are only right for these platforms
#macro AVO_SPOT_WAYS global.avo_spot_ways
global.avo_spot_ways = [
	[999, 93, 103, 64, 83, 45, 83, 45, 86, 50, 94, 94, 57, 57, 8, 8, 49, 49, 37, 27, 28, 48],
	[0, 27, 26, 61, 37, 73, 48, 83, 58, 94, 64, 101, 67, 101, 81, 999, 96, 999, 66, 74, 84, 95],
	[27, 0, 61, 26, 73, 37, 83, 48, 94, 58, 27, 64, 30, 64, 43, 76, 58, 91, 28, 36, 46, 57],
	[18, 55, 0, 27, 26, 61, 37, 73, 48, 83, 64, 101, 64, 101, 71, 104, 85, 999, 47, 62, 73, 84],
	[56, 18, 27, 0, 61, 26, 73, 37, 83, 48, 27, 64, 27, 64, 33, 66, 47, 80, 9, 24, 35, 46],
	[58, 84, 18, 55, 0, 27, 26, 61, 37, 73, 92, 999, 64, 101, 64, 101, 74, 107, 48, 45, 61, 74],
	[87, 58, 56, 18, 27, 0, 61, 26, 73, 37, 60, 96, 27, 64, 27, 64, 36, 69, 11, 8, 23, 36],
	[92, 999, 58, 84, 18, 55, 0, 27, 26, 61, 999, 999, 92, 999, 64, 101, 65, 101, 77, 52, 45, 62],
	[999, 91, 87, 58, 56, 18, 27, 0, 61, 26, 95, 999, 61, 98, 27, 64, 27, 64, 44, 15, 8, 24],
	[999, 999, 92, 105, 58, 84, 18, 55, 0, 27, 999, 999, 93, 999, 67, 104, 64, 101, 87, 74, 53, 45],
	[999, 999, 999, 86, 87, 58, 56, 18, 27, 0, 999, 999, 75, 999, 34, 72, 27, 64, 70, 54, 16, 8],
	[64, 27, 64, 27, 73, 37, 83, 48, 94, 59, 0, 27, 29, 61, 43, 76, 58, 91, 28, 36, 46, 57],
	[101, 64, 101, 65, 999, 75, 999, 86, 999, 96, 27, 0, 61, 29, 76, 43, 91, 58, 66, 74, 84, 95],
	[64, 27, 64, 27, 64, 27, 69, 34, 80, 44, 24, 59, 0, 27, 29, 61, 43, 76, 8, 18, 31, 43],
	[101, 64, 101, 64, 101, 64, 106, 71, 999, 82, 59, 24, 27, 0, 61, 29, 76, 43, 45, 56, 69, 81],
	[999, 75, 89, 51, 64, 27, 64, 27, 66, 30, 74, 107, 24, 59, 0, 27, 29, 61, 20, 9, 9, 28],
	[999, 999, 999, 88, 101, 64, 101, 64, 103, 68, 999, 74, 76, 24, 27, 0, 61, 29, 55, 45, 46, 66],
	[999, 999, 999, 84, 88, 50, 64, 27, 64, 27, 999, 999, 74, 109, 24, 59, 0, 27, 68, 45, 14, 8],
	[999, 999, 999, 999, 999, 88, 101, 64, 101, 64, 999, 999, 999, 74, 76, 24, 27, 0, 106, 84, 50, 45],
	[53, 15, 35, 0, 52, 18, 64, 29, 74, 40, 18, 55, 18, 55, 25, 58, 39, 72, 1, 16, 27, 38],
	[82, 44, 53, 15, 35, 0, 52, 18, 64, 29, 50, 86, 18, 55, 18, 55, 28, 61, 7, 0, 15, 28],
	[999, 78, 82, 49, 53, 15, 35, 0, 52, 18, 84, 999, 52, 89, 18, 55, 19, 55, 34, 11, 1, 16],
	[999, 999, 999, 81, 82, 49, 53, 15, 35, 0, 999, 999, 74, 999, 28, 65, 18, 55, 65, 45, 13, 0]
];

function avo_part_spots(timeline) {
	#region Setup
	spot_now = -1; //Place on the list, -1 is where the player starts
	spot_last = -1;
	spot_active = false;
	pellets = [];

	spots_begin = function() {
		if (!avo_scene(33, 2, "miku")) {
			return;
		}

		instance_destroy(objAvoCherry);
		avo_restore_platforms();
		avo_flash(12);
		avo_shake(6, 12);
		avo_move_player(400, 343.4); //In the middle of the platform
		avo_effects().marker = 0; //It has its own effect
		spot_now = -1;
		spot_last = -1;
		spot_active = false;
		pellets = [];

		//The whole room can be seen for a moment, then the camera goes to the player
		cam_zoom = 1;
		cam_x = AVO_PLAYER.x;
		cam_y = AVO_PLAYER.y;
		cam_follow = 0.2;

		avo_draw(AVO_DEPTH_BACK, -1, function() {
			var beat = 1 - frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT);
			var miku_y = 330 + 7 * dsin(clock * 1.6);
			var angle = 1.5 * dsin(clock * 1.1);
			gpu_set_blendmode(bm_add);
			draw_circle_color(640, miku_y, 270, merge_color(c_black, #20C8B8, 0.32 + 0.12 * beat), c_black, false);
			gpu_set_blendmode(bm_normal);
			draw_sprite_ext(sprAvoMiku, 0, 640, miku_y, 0.85, 0.85, angle, c_white, 1);
		});

		//The player comes together from thin lines in a column of light
		avo_draw(AVO_DEPTH_FRONT, 44, function() {
			if (objAvoController.dead) {
				return;
			}

			var player = AVO_PLAYER;
			var part = min(clock / AVO_SPOT_WAIT, 1);
			var light = 1 - min(clock / 26, 1);
			gpu_set_blendmode(bm_add);

			if (light > 0) {
				var width = 46 * light * light;
				draw_set_color(merge_color(c_black, #30E8D8, light));
				draw_rectangle(player.x - width, 32, player.x + width, player.y + 9, false);
				draw_set_color(merge_color(c_black, c_white, light));
				draw_rectangle(player.x - width * 0.35, 32, player.x + width * 0.35, player.y + 9, false);
			}

			//Small lights fly into the player
			if (part < 1) {
				for (var i = 0; i < 26; i++) {
					var dist = (1 - part) * (1 - part) * (50 + 37 * (i % 5));
					var dir = i * 137.5 + clock * 5;
					draw_set_color((i % 2 == 0) ? #60FFF0 : #FF90C8);
					draw_circle(player.x + lengthdir_x(dist, dir), player.y + lengthdir_y(dist, dir), 2.5, false);
				}
			}

			//Then two rings go out
			for (var i = 0; i < 2; i++) {
				var ring = (clock - AVO_SPOT_WAIT - i * 5) / 22;

				if (ring > 0 && ring < 1) {
					draw_set_color(merge_color((i == 0) ? #60FFF0 : #FF90C8, c_black, ring));

					for (var j = 0; j < 4; j++) {
						draw_circle(player.x, player.y, 8 + 100 * (1 - sqr(1 - ring)) + j * 0.5, true);
					}
				}
			}

			gpu_set_blendmode(bm_normal);

			if (part < 1) {
				var sprite = player.sprite_index;
				var left = sprite_get_xoffset(sprite) * player.xscale;
				var top = sprite_get_yoffset(sprite);
				gpu_set_fog(true, c_white, 0, 0);

				for (var i = 0; i < sprite_get_height(sprite); i += 2) {
					var off = ((i % 4 == 0) ? -1 : 1) * 70 * power(1 - part, 2);
					draw_sprite_part_ext(sprite, player.image_index, 0, i, sprite_get_width(sprite), 2, player.x - left + off, player.y - top + i, player.xscale, 1, c_white, part);
				}

				gpu_set_fog(false, c_white, 0, 0);
			}
		});
	};

	///Can a new pellet be here
	pellet_fits = function(place_x, place_y) {
		//It has to appear out of the view and it can't be in a platform
		var width = room_width / AVO_SPOT_ZOOM / 2 + 25;
		var height = room_height / AVO_SPOT_ZOOM / 2 + 25;

		if (abs(place_x - AVO_PLAYER.x) < width && abs(place_y - AVO_PLAYER.y) < height) {
			return false;
		}

		if (collision_rectangle(place_x - 7, place_y - 7, place_x + 7, place_y + 7, objBlock, false, true) != noone) {
			return false;
		}

		if (spot_active && point_distance(place_x, place_y, AVO_SPOTS[spot_now][0], AVO_SPOTS[spot_now][1]) < AVO_SPOT_RADIUS + 26) {
			return false;
		}

		for (var i = 0; i < array_length(pellets); i++) {
			if (point_distance(place_x, place_y, pellets[i].x, pellets[i].y) < AVO_PELLET_GAP) {
				return false;
			}
		}

		return true;
	};

	pellets_add = function(count) {
		for (var tries = 0; tries < count * 12 && count > 0 && array_length(pellets) < AVO_PELLETS; tries++) {
			var place_x = random_range(50, 620);
			var place_y = random_range(50, 560);

			if (pellet_fits(place_x, place_y)) {
				var pink = (irandom(2) == 0);
				var drift = (irandom(2) == 0) ? random_range(0.2, 0.45) : 0; //Every third one also moves slowly
				var dir = random(360);
				array_push(pellets, {
					x: place_x, y: place_y, hspd: lengthdir_x(drift, dir), vspd: lengthdir_y(drift, dir), wide: random_range(5, 11), turn: random(360), pace: random_range(1.3, 2.1),
					cherry: avo_cherry(place_x, place_y, 0, 0, {sprite: sprAvoPellet, frame: (pink) ? 1 : 0, tint: (pink) ? #FF7088 : #30E8E8, scale: 0.42, glow: 2.4, fade: 20, trail: 0})
				});
				count--;
			}
		}
	};

	spot_check = function() {
		if (!spot_active || dead) {
			return;
		}

		var spot = AVO_SPOTS[spot_now];

		if (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, spot[0], spot[1]) > AVO_SPOT_RADIUS + 6) {
			avo_strike( #40FFF0);

			if (instance_exists(strike)) {
				strike.keep = true; //The next attack can't remove it before it hits
			}
		}
	};

	spot_choose = function(steps) {
		var ways = AVO_SPOT_WAYS[spot_now + 1];
		var pool = [];

		for (var i = 0; i < array_length(ways); i++) {
			if (ways[i] >= AVO_SPOT_NEAR && ways[i] <= AVO_SPOT_FAR && i != spot_last) { //Never back to the one before
				array_push(pool, i);
			}
		}

		spot_last = spot_now;
		spot_now = pool[irandom(array_length(pool) - 1)];
		spot_active = true;
		var place = AVO_SPOTS[spot_now];

		//Nothing can be in the way inside of it
		for (var i = array_length(pellets) - 1; i >= 0; i--) {
			if (point_distance(pellets[i].x, pellets[i].y, place[0], place[1]) < AVO_SPOT_RADIUS + 26) {
				avo_vanish(pellets[i].cherry, 12);
				array_delete(pellets, i, 1);
			}
		}

		avo_draw(layer_get_depth(AVO_BLOCK_LAYER) - 50, steps + 14, function() {
			var part = min(clock / steps, 1);
			var after = max(clock - steps, 0) / 14;
			var inside = (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, spot_x, spot_y) <= AVO_SPOT_RADIUS + 6);
			var color = (inside) ? #A0FFD0 : #40FFF0;
			var radius = AVO_SPOT_RADIUS * min(clock / 8, 1) + 60 * after;
			gpu_set_blendmode(bm_add);
			draw_circle_color(spot_x, spot_y, radius, merge_color(c_black, color, 0.12 * (1 - after)), merge_color(c_black, color, (inside ? 0.6 : 0.4) * (1 - after)), false);

			//The thick line closes exactly when the time is over
			for (var dir = 0; dir < 360; dir += 9) {
				var width = (dir < 360 * part) ? 4 : 1;
				var line = merge_color(color, c_black, (dir < 360 * part) ? after : max(after, 0.35));
				draw_line_width_color(spot_x + lengthdir_x(radius, 90 - dir), spot_y + lengthdir_y(radius, 90 - dir), spot_x + lengthdir_x(radius, 81 - dir), spot_y + lengthdir_y(radius, 81 - dir), width, line, line);
			}

			gpu_set_blendmode(bm_normal);
		}, {spot_x: place[0], spot_y: place[1], steps: steps});

		//Arrow next to the player
		avo_draw(AVO_DEPTH_FRONT, steps, function() {
			var dist = point_distance(AVO_PLAYER.x, AVO_PLAYER.y, spot_x, spot_y);

			if (dist <= AVO_SPOT_RADIUS + 6 || objAvoController.dead) {
				return;
			}

			var dir = point_direction(AVO_PLAYER.x, AVO_PLAYER.y, spot_x, spot_y);
			var off = 27 + 3 * dsin(clock * 14) + 26 * power(max(1 - clock / 10, 0), 2);
			var arrow_x = AVO_PLAYER.x + lengthdir_x(off, dir);
			var arrow_y = AVO_PLAYER.y - 2 + lengthdir_y(off, dir);

			//The same arrow three times: dark edge, color, and a white one inside
			for (var i = 0; i < 3; i++) {
				var size = [11, 9, 5][i];
				var color = [c_black, #40FFF0, c_white][i];
				draw_triangle_color(arrow_x + lengthdir_x(size, dir), arrow_y + lengthdir_y(size, dir), arrow_x + lengthdir_x(size, dir + 140), arrow_y + lengthdir_y(size, dir + 140), arrow_x + lengthdir_x(size, dir - 140), arrow_y + lengthdir_y(size, dir - 140), color, color, color, false);
			}
		}, {spot_x: place[0], spot_y: place[1]});
	};
	#endregion

	timeline.during(avo_bar(33), avo_bar(36) - 0.03, function() {
		spots_begin();

		if (!dead) {
			AVO_PLAYER.visible = (time > avo_bar(33) + (AVO_SPOT_WAIT - 1) / AVO_FPS);
		}

		//They swing slowly like in the wind
		for (var i = 0; i < array_length(pellets); i++) {
			var pellet = pellets[i];
			pellet.x += pellet.hspd;
			pellet.y += pellet.vspd;
			pellet.turn += pellet.pace;

			with (pellet.cherry) {
				x = pellet.x + pellet.wide * dsin(pellet.turn) + pellet.wide * 0.4 * dsin(pellet.turn * 2.3 + 80);
				y = pellet.y + pellet.wide * dcos(pellet.turn * 0.8 + 40) + pellet.wide * 0.4 * dsin(pellet.turn * 1.9);
			}
		}
	});

	//The camera goes to the player and the first pellets appear around the view
	timeline.at(avo_bar(33) + 11 / AVO_FPS, function() {
		spots_begin();

		if (!dead) {
			avo_zoom(AVO_SPOT_ZOOM);
		}

		pellets_add(48);
	});

	//More of them later, also where the player has already been
	timeline.beats(avo_bar(33, 1), AVO_BEAT / 2, 21, function() {
		spots_begin();

		if (!dead) {
			avo_zoom(AVO_SPOT_ZOOM);
		}

		pellets_add(4);
	});

	timeline.at(avo_bar(33) + AVO_SPOT_WAIT / AVO_FPS, function() {
		spots_begin();
		spot_choose(round(AVO_BEAT * 4 * AVO_FPS) - AVO_SPOT_WAIT);
	});

	//The lightning needs a moment, so it hits right before the bar
	timeline.beats(avo_bar(34) - 0.12, AVO_BEAT * 4, 3, function() {
		spots_begin();
		spot_check();
	});

	timeline.beats(avo_bar(34), AVO_BEAT * 4, 2, function() {
		spots_begin();
		avo_shake(4, 8);
		spot_choose(round(AVO_BEAT * 4 * AVO_FPS));
	});
}
#endregion

#region 1:06.5 - 1:08.4 Rain, the slow part of it makes 1 2 3 upside down at the bottom, then GO! jumps out in the middle
#macro AVO_RAIN_W 78 //Size of a digit
#macro AVO_RAIN_H 144
#macro AVO_RAIN_SPACE 140 //Between the middles of digits
#macro AVO_RAIN_Y 484
#macro AVO_RAIN_FLY 10 //Steps the cherries need to get to the digit, they can't kill before that
#macro AVO_RAIN_GO_Y 250
#macro AVO_RAIN_GO_SCALE 1.5

function avo_part_rain(timeline) {
	#region Setup
	rain_slow = [];
	rain_used = [];
	rain_look = undefined; //[x, y, zoom] where the camera jumps
	rain_letters = [
		[[1, 0, 0, 0], [0, 0, 0, 1], [0, 1, 1, 1], [1, 1, 1, 0.5], [1, 0.5, 0.55, 0.5]],
		[[0, 0, 1, 0], [1, 0, 1, 1], [1, 1, 0, 1], [0, 1, 0, 0]],
		[[0.5, 0, 0.5, 0.7], [0.5, 1, 0.5, 1]]
	];

	//The digits of attack 9 turned around
	rain_digits = [];

	for (var i = 0; i < 3; i++) {
		rain_digits[i] = array_map(numbers_digits[i], function(line) {
			return [1 - line[0], 1 - line[1], 1 - line[2], 1 - line[3]];
		});
	}

	rain_begin = function() {
		if (avo_scene(36, -1, "stars")) {
			avo_vanish(objAvoCherry, 10);

			if (started_here) {
				avo_move_player(AVO_INTRO_X, 480);
			}
		}
	};

	rain_go = function() {
		var letters = [];

		for (var i = 0; i < 3; i++) {
			var places = avo_places_lines(rain_letters[i], AVO_INTRO_X + (i - 1) * 145, AVO_RAIN_GO_Y, 96, 146, 24);

			for (var j = 0; j < array_length(places); j++) {
				var letter = avo_cherry(places[j][0], places[j][1], 90 + choose(-1, 1) * random_range(5, 10), 0, {scale: 0, color: [ #40FF80, #FFF050, #40FF80][i], harmless: true, dim: 0.95, glow: 1.8, area: [-100, -200, 900, 700]});
				array_push(letters, letter);
			}
		}

		//They grow suddenly, then fly up faster and faster and disappear. It goes on in the next attack
		avo_draw(0, 70, function() {}, {letters: letters, keep: true}, function() {
			var part = min(clock / 6, 1);
			var size = AVO_RAIN_GO_SCALE * (part + 0.35 * dsin(part * 180));

			for (var i = 0; i < array_length(letters); i++) {
				with (letters[i]) {
					image_xscale = size;
					image_yscale = size;

					if (other.clock > 12) {
						speed += 0.3;
						dim -= 0.95 / 45;

						if (dim <= 0) {
							instance_destroy();
						}
					}
				}
			}
		});
	};
	#endregion

	//Fast ones that kill
	timeline.during(avo_bar(36), avo_bar(36, 2), function() {
		rain_begin();
		avo_cherry(random_range(45, 755), 36, 270, random_range(13, 16), {scale: 0.75, color: #80C0FF});
	});

	//Slow ones that are still falling when they are needed for the digits
	timeline.during(avo_bar(36, 0.25), avo_bar(36, 2.5), function() {
		rain_begin();

		repeat (3) {
			array_push(rain_slow, avo_cherry(random_range(45, 755), 36, 270, random_range(2, 18), {scale: 0.75, drag: 18, speed_min: 0.5, harmless: true, dim: 0.5, color: merge_color( #4060FF, #A0D0FF, random(1))}));
		}
	});

	//1 is on the right. They are ready on the tapped beats (frames 3372, 3384 and 3395)
	timeline.beats(avo_bar(36, 2) - AVO_RAIN_FLY / AVO_FPS, AVO_BEAT / 2, 3, function(i) {
		rain_begin();
		rain_used = array_concat(rain_used, avo_write(rain_slow, rain_digits[i], AVO_INTRO_X + (1 - i) * AVO_RAIN_SPACE, AVO_RAIN_Y, AVO_RAIN_W, AVO_RAIN_H, 13, c_red, AVO_RAIN_FLY));
	});

	timeline.beats(avo_bar(36, 2), AVO_BEAT / 2, 3, function(i) {
		rain_begin();
		rain_look = [AVO_INTRO_X + (1 - i) * AVO_RAIN_SPACE * 1.4, AVO_RAIN_Y, 1.35];
		avo_shake(7, 10);
	});

	//The fourth beat (frame 3408)
	timeline.at(avo_bar(36, 3.5), function() {
		rain_begin();
		rain_go();
		rain_look = [AVO_INTRO_X, AVO_RAIN_GO_Y, 1.5];
		avo_shake(10, 12);
	});

	//The camera jumps to every one of them in a few steps, but the player always stays on the screen
	timeline.during(avo_bar(36, 2), avo_bar(37) - 0.02, function() {
		if (rain_look == undefined || dead || part_now != 36) {
			return;
		}

		if (cam_fixed == undefined) {
			cam_fixed = [cam_x, cam_y];
		}

		var half_w = room_width / rain_look[2] / 2;
		var half_h = room_height / rain_look[2] / 2;
		var goal_x = clamp(clamp(rain_look[0], AVO_PLAYER.x - half_w + 50, AVO_PLAYER.x + half_w - 50), half_w, room_width - half_w);
		var goal_y = clamp(clamp(rain_look[1], AVO_PLAYER.y - half_h + 50, AVO_PLAYER.y + half_h - 50), half_h, room_height - half_h);
		cam_fixed[0] = lerp(cam_fixed[0], goal_x, 0.45);
		cam_fixed[1] = lerp(cam_fixed[1], goal_y, 0.45);
		cam_goal = rain_look[2];
		cam_zoom = lerp(cam_zoom, cam_goal, 0.35);
	});
}
#endregion

#region 1:08.4 - 1:23.1 Chorus: flower, walls, waves and beams, 2 bars of each
#macro AVO_WALL_SPEED 6
#macro AVO_WALL_GAP 62 //Half of the gap

function avo_part_chorus(timeline) {
	#region Setup
	flower_angle = random(360);
	flower_index = 0;
	wall_y = AVO_INTRO_Y;

	chorus_begin = function(part, style) {
		if (!avo_scene(part, -1, style)) {
			return;
		}

		if (part == 37) {
			avo_flash(12);
			avo_fly_away(rain_used, 30);
			avo_vanish(rain_slow, 15);
		} else {
			avo_vanish(objAvoCherry, 25);
		}

		if (started_here) {
			avo_move_player((part == 39) ? 200 : AVO_INTRO_X, 480);
		}
	};
	#endregion

	#region Flower from the middle, it turns the other way in the second bar
	timeline.every(avo_bar(37), avo_bar(39) - 0.1, 0.07, function(i) {
		chorus_begin(37, "tunnel");

		//A short break before it turns around
		if (time > avo_bar(37, 3.5) && time < avo_bar(38)) {
			return;
		}

		var turn = (time < avo_bar(38)) ? 1 : -1;
		flower_angle += 13 * turn;
		flower_index++;

		//Not right on the player
		if (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, AVO_INTRO_X, AVO_INTRO_Y) > 60) {
			avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 4, 6, flower_angle, 3.6, 0, {scale: 0.7, curve: 0.35 * turn, life: 130, color: avo_rainbow(flower_index / 6)});
		}
	});

	timeline.beats(avo_bar(37), AVO_BEAT, 8, function() {
		chorus_begin(37, "tunnel");
		avo_shake(5, 8);
	});
	#endregion

	#region Walls with a gap from the right side
	timeline.beats(avo_bar(39), AVO_BEAT, 6, function(i) {
		chorus_begin(39, "stars");
		wall_y = clamp(wall_y + choose(-1, 1) * random_range(35, 70), 120, 488);

		for (var pos = 42; pos <= 566; pos += 20) {
			if (abs(pos - wall_y) > AVO_WALL_GAP) {
				avo_cherry(768, pos, 180, AVO_WALL_SPEED, {scale: 0.9, color: avo_rainbow(i), glow: 2});
			}
		}

		avo_shake(5, 8);
	});
	#endregion

	#region Waves that jump out of the floor and the ceiling in turns
	timeline.beats(avo_bar(41), AVO_BEAT, 7, function(i) {
		chorus_begin(41, "night");

		var up = (i % 2 == 0);

		for (var j = 0; j < 12; j++) {
			var spot = 32 + 736 / 12 * (j + random(1));
			avo_cherry(spot, (up) ? 590 : 18, ((up) ? 90 : 270) + random_range(-12, 12), random_range(8, 14), {scale: 0.85, grav: 0.2, grav_dir: (up) ? 270 : 90, area: [-20, -20, 820, 628], color: (up) ? #40D0FF : #FF70D0, glow: 2, life: 120});
		}

		avo_shake(6, 10);
	});
	#endregion

	#region Beams on every beat, one of them always goes through the player
	timeline.beats(avo_bar(43), AVO_BEAT, 6, function(i) {
		chorus_begin(43, "tunnel");

		var color = avo_rainbow(i);

		if (i < 4) {
			//Columns and rows in turns
			for (var j = 0; j < 4; j++) {
				if (i % 2 == 0) {
					avo_beam((j == 0) ? AVO_PLAYER.x : random_range(50, 750), 32, 270, 544, 22, 10, color, 14);
				} else {
					avo_beam(32, (j == 0) ? AVO_PLAYER.y : random_range(50, 560), 0, 736, 22, 10, color, 14);
				}
			}
		} else {
			//Two crossed ones on the player, they are shown 2 beats earlier
			var angle = random(90);

			for (var j = 0; j < 2; j++) {
				avo_beam(AVO_PLAYER.x - lengthdir_x(900, angle + 90 * j), AVO_PLAYER.y - lengthdir_y(900, angle + 90 * j), angle + 90 * j, 1800, 45, 10, color, 14);
			}
		}
	});

	timeline.beats(avo_bar(43, 1), AVO_BEAT, 7, function() {
		chorus_begin(43, "tunnel");
		avo_shake(8, 8);
	});

	timeline.beats(avo_bar(43), AVO_BEAT / 2, 14, function() {
		chorus_begin(43, "tunnel");
		avo_cherry(random_range(45, 755), 36, random_range(250, 290), random_range(2, 3.5), {scale: 0.7, color: c_white});
	});
	#endregion
}
#endregion
