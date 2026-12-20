///Attacks from 0:53 to 1:23, the list of them is at the top of scrAvoAttacks

#region 0:53.4 - 0:57.3 Platform in the middle with a big cherry above it, everything happens on the words of the song
#macro AVO_PRE_Y 340 //Top of the platform
#macro AVO_PRE_HALF 144 //Half of its width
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

	pre_begin = function() {
		if (!avo_scene(29, 2, "halo")) {
			return;
		}

		avo_squares(1, 1, 9);
		instance_destroy(objAvoCherry);
		avo_platform(AVO_INTRO_X - AVO_PRE_HALF, AVO_INTRO_X + AVO_PRE_HALF, AVO_PRE_Y, #90C8FF, true);
		avo_camera_fix(AVO_INTRO_X, AVO_PRE_CAMERA_Y, AVO_PRE_ZOOM);

		//Close to one of the edges, there is only a moment to get off the platform
		avo_move_player(AVO_INTRO_X + choose(-1, 1) * (AVO_PRE_HALF - 30), AVO_PRE_Y - 9);
		pre_ball = avo_cherry(AVO_INTRO_X, 130, 0, 0, {scale: 2.4, color: #FF6060, glow: 2, fade: 8});
		avo_light( #90C8FF, [AVO_INTRO_X - AVO_PRE_HALF, AVO_PRE_Y, AVO_INTRO_X + AVO_PRE_HALF, AVO_PRE_Y + 12], [5, 9, 14, 18], 0.5);
	};

	//3 red ones and 3 blue ones in turns, in the middle of the left and the right side they are red
	pre_is_red = function(index) {
		return ((index + 1) % 6 < 3);
	};

	//Falls from the top of the view and stays on the platform
	pre_drop = function(x) {
		var cherry = avo_cherry(x, AVO_PRE_Y - 138, 0, 0, {scale: 0.65, color: c_yellow, glow: 2});
		avo_fly_to(cherry, x, AVO_PRE_Y - 7, 11);
		array_push(pre_stuck, cherry);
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

	#region Yellow cherries fall on the platform from its edges to the middle, then from the middle to the edges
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

	#region All of them jump up, the ones in the middle the highest. They land together and break up, then the platform is free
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

#region 1:01.0 - 1:06.5 Get into the next circle in time
#macro AVO_ZONE_RADIUS 74

function avo_part_zones(timeline) {
	#region Setup
	zone_x = AVO_INTRO_X;
	zone_y = AVO_INTRO_Y;

	zone_begin = function() {
		if (!avo_scene(33, -1, "night")) {
			return;
		}

		avo_vanish(objAvoCherry, 10);

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		zone_x = AVO_PLAYER.x;
		zone_y = AVO_PLAYER.y;
	};
	#endregion

	#region A new circle every 2 beats, 2 beats later whoever is outside of it dies
	timeline.beats(avo_bar(33), AVO_BEAT * 2, 6, function(i) {
		zone_begin();

		var new_x, new_y, dist;

		do {
			new_x = random_range(120, 680);
			new_y = random_range(120, 488);
			dist = point_distance(new_x, new_y, zone_x, zone_y);
		} until (dist > 125 && dist < 185);

		zone_x = new_x;
		zone_y = new_y;

		avo_draw(AVO_DEPTH_BACK - 1, 54, function() {
			var part = min(clock / 46, 1);
			var ready = (clock >= 46);
			var color = (ready) ? c_white : #40FF90;
			gpu_set_blendmode(bm_add);
			draw_circle_color(zone_x, zone_y, AVO_ZONE_RADIUS * part, #104828, #209060, false);
			gpu_set_blendmode(bm_normal);

			//The thick line closes exactly when it gets solid
			for (var dir = 0; dir < 360; dir += 6) {
				var width = (dir < 360 * part) ? 6 : 2;
				draw_line_width_color(zone_x + lengthdir_x(AVO_ZONE_RADIUS, dir), zone_y + lengthdir_y(AVO_ZONE_RADIUS, dir), zone_x + lengthdir_x(AVO_ZONE_RADIUS, dir + 6.5), zone_y + lengthdir_y(AVO_ZONE_RADIUS, dir + 6.5), width, color, color);
			}
		}, {zone_x: zone_x, zone_y: zone_y}, function() {
			if (clock == 46) {
				avo_flash(9, #FF3040);
				avo_shake(7, 10);

				if (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, zone_x, zone_y) > AVO_ZONE_RADIUS + 4) {
					kill_player();
				}
			}
		});
	});
	#endregion

	#region Cherries that get in the way
	timeline.beats(avo_bar(33, 0.5), AVO_BEAT / 2, 22, function(i) {
		zone_begin();

		var side = choose(-1, 1);
		var start_x = AVO_INTRO_X + side * 350;
		var start_y = random_range(60, 548);
		var dir = (i % 2 == 0) ? avo_aim(start_x, start_y) : ((side == 1) ? 180 : 0) + random_range(-20, 20);
		avo_cherry(start_x, start_y, dir, 4.5, {scale: 0.8, color: (i % 2 == 0) ? #FF8040 : #FFD040, glow: 2, fade: 5});
	});
	#endregion
}
#endregion

#region 1:06.5 - 1:08.4 Rain, the slow part of it makes GO!
function avo_part_rain(timeline) {
	#region Setup
	rain_slow = [];
	rain_used = [];
	rain_letters = [
		[[1, 0, 0, 0], [0, 0, 0, 1], [0, 1, 1, 1], [1, 1, 1, 0.5], [1, 0.5, 0.55, 0.5]],
		[[0, 0, 1, 0], [1, 0, 1, 1], [1, 1, 0, 1], [0, 1, 0, 0]],
		[[0.5, 0, 0.5, 0.7], [0.5, 1, 0.5, 1]]
	];

	rain_begin = function() {
		if (avo_scene(36, -1, "stars")) {
			avo_vanish(objAvoCherry, 10);

			if (started_here) {
				avo_move_player(AVO_INTRO_X, 480);
			}
		}
	};
	#endregion

	//Fast ones that kill
	timeline.during(avo_bar(36), avo_bar(36, 2), function() {
		rain_begin();
		avo_cherry(random_range(45, 755), 36, 270, random_range(13, 16), {scale: 0.75, color: #80C0FF});
	});

	//Slow ones that are still falling when they are needed for the letters
	timeline.during(avo_bar(36, 1), avo_bar(36, 2.5), function() {
		rain_begin();

		repeat (3) {
			array_push(rain_slow, avo_cherry(random_range(45, 755), 36, 270, random_range(2, 8), {scale: 0.75, drag: 18, speed_min: 0.5, harmless: true, color: merge_color(#4060FF, #A0D0FF, random(1))}));
		}
	});

	timeline.beats(avo_bar(36, 2.5), AVO_BEAT / 2, 3, function(i) {
		rain_begin();
		rain_used = array_concat(rain_used, avo_write(rain_slow, rain_letters[i], AVO_INTRO_X + (i - 1) * 130, 190, 84, 130, 13, [c_red, c_yellow, c_lime][i], 5));
		avo_shake(7, 10);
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
