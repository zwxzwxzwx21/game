///Attacks from 0:53 to 1:23, the list of them is at the top of scrAvoAttacks

#region 0:53.6 - 0:57.3 Platform in the middle with a big cherry above it
#macro AVO_PRE_Y 340 //Top of the platform
#macro AVO_PRE_HALF 144 //Half of its width

function avo_part_pre(timeline) {
	#region Setup
	pre_ball = noone;
	pre_cherries = [];
	pre_circle = [];
	pre_stuck = [];
	pre_side = choose(0, 1);

	pre_begin = function() {
		if (!avo_scene(29, 2, "night")) {
			return;
		}

		avo_squares(1, 1, 12);
		instance_destroy(objAvoCherry);
		avo_platform(AVO_INTRO_X - AVO_PRE_HALF, AVO_INTRO_X + AVO_PRE_HALF, AVO_PRE_Y);
		avo_floor(42, 758, 562);
		avo_move_player(AVO_INTRO_X + choose(-50, 50), AVO_PRE_Y - 9); //Not right below the big cherry
		pre_ball = avo_cherry(AVO_INTRO_X, 130, 0, 0, {scale: 2.4, color: #FF6060, glow: 2, fade: 8});
	};

	//Falls from the top and lands on the platform
	pre_drop = function(x, color) {
		var cherry = avo_cherry(x, 70, 0, 0, {scale: 0.85, color: color, glow: 2});
		avo_fly_to(cherry, x, AVO_PRE_Y - 9, 11);
		return cherry;
	};
	#endregion

	#region The big cherry falls, a circle jumps out of it and comes back
	timeline.at(avo_bar(29), function() {
		pre_begin();
	});

	timeline.at(avo_bar(29, 0.3), function() {
		pre_begin();

		with (pre_ball) {
			gravity = 1.5; //Hits the platform exactly on the next beat
		}
	});

	timeline.at(avo_bar(29, 1), function() {
		pre_begin();
		instance_destroy(pre_ball);

		for (var i = 0; i < 13; i++) {
			array_push(pre_cherries, avo_cherry(AVO_INTRO_X, AVO_PRE_Y - 14, 8 + 164 / 12 * i, 6, {travel: 14, scale: 0.85, color: #FF6060, glow: 2}));
		}

		avo_shake(9, 12);
	});

	timeline.at(avo_bar(29, 2), function() {
		pre_begin();

		for (var i = 0; i < array_length(pre_cherries); i++) {
			avo_fly_to(pre_cherries[i], AVO_INTRO_X, AVO_PRE_Y - 10, 9);
		}
	});
	#endregion

	#region Circle of two colors, the red one always flies away first
	timeline.at(avo_bar(29, 2.5), function() {
		pre_begin();
		avo_vanish(pre_cherries, 4);
		pre_circle = avo_ring(AVO_INTRO_X, AVO_PRE_Y - 6, 28, 8, 360 / 56, 0, 0, {scale: 0.7});
		avo_orbit(pre_circle, AVO_INTRO_X, AVO_PRE_Y - 6, 0, 84, 11);

		//In pairs of the same color. On the left and right, where the platform is, it's one whole pair
		for (var i = 0; i < 28; i++) {
			var first = (((i + 1) div 2 + pre_side) % 2 == 0);
			pre_circle[i].image_blend = (first) ? #FF4040 : #40A0FF;
			pre_circle[i].glow = (first) ? 2.5 : 0;
		}

		avo_shake(6, 10);
	});

	timeline.beats(avo_bar(29, 3), AVO_BEAT / 2, 2, function(color) {
		pre_begin();

		for (var i = 0; i < array_length(pre_circle); i++) {
			if (((i + 1) div 2 + pre_side) % 2 == color) {
				avo_orbit_release([pre_circle[i]], 1, 1, {accel: 0.5, speed_max: 10});
			}
		}

		avo_shake(6, 10);
	});
	#endregion

	#region Cherries fall on the platform from its edges to the middle, jump off, and then fall from the middle to the edges
	timeline.beats(avo_bar(30), AVO_BEAT / 2, 4, function(i) {
		pre_begin();

		for (var side = -1; side <= 1; side += 2) {
			array_push(pre_stuck, pre_drop(AVO_INTRO_X + side * (134 - 30 * i), c_yellow));
		}

		avo_shake(3, 6);
	});

	timeline.at(avo_bar(30, 2), function() {
		pre_begin();

		for (var i = 0; i < array_length(pre_stuck); i++) {
			with (pre_stuck[i]) {
				move_steps = 0;
				hspeed = sign(x - AVO_INTRO_X) * 4;
				vspeed = -6;
				gravity = 0.5;
			}
		}

		avo_shake(6, 10);
	});

	timeline.beats(avo_bar(30, 2.5), AVO_BEAT / 2, 3, function(i) {
		pre_begin();

		for (var side = -1; side <= 1; side += 2) {
			var cherry = pre_drop(AVO_INTRO_X + side * 55 * i, #FF60A0);
			cherry.life = 14;
		}

		avo_shake(3, 6);
	});
	#endregion
}
#endregion

#region 0:57.3 - 1:01.0 A circle follows the player, then its cherries fly to the middle one by one
#macro AVO_SHELL_RADIUS 95
#macro AVO_SHELL_COUNT 20
#macro AVO_SHELL_WAY 4 //This many cherries make the way out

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

	shell_begin = function() {
		if (avo_scene(31, -1, "stars")) {
			avo_vanish(objAvoCherry, 15);

			if (started_here) {
				avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
			}
		}
	};
	#endregion

	for (var bar = 31; bar < 33; bar++) {
		#region It follows the player and can't kill yet
		timeline.at(avo_bar(bar), function() {
			shell_begin();
			shell_turn *= -1;
			shell_first = irandom(AVO_SHELL_COUNT - 1);
			shell_ring = avo_ring(AVO_PLAYER.x, AVO_PLAYER.y, AVO_SHELL_COUNT, AVO_SHELL_RADIUS * 2.5, random(360), 0, 0, {scale: 0.9, color: #B050FF, harmless: true, dim: 0.55, glow: 1.5});
			avo_orbit(shell_ring, AVO_PLAYER.x, AVO_PLAYER.y, 3, AVO_SHELL_RADIUS, 14);

			//The way out has another color from the start
			for (var i = 0; i < AVO_SHELL_WAY; i++) {
				shell_get(i).image_blend = c_white;
			}
		});

		timeline.during(avo_bar(bar), avo_bar(bar, 2), function() {
			shell_begin();
			avo_orbit_move(shell_ring, AVO_PLAYER.x, AVO_PLAYER.y);
		});

		timeline.beats(avo_bar(bar, 0.5), AVO_BEAT / 2, 4, function() {
			shell_begin();

			for (var i = 0; i < array_length(shell_ring); i += 5) {
				var spot = shell_ring[(i + irandom(4)) % array_length(shell_ring)];

				if (instance_exists(spot)) {
					avo_cherry(spot.x, spot.y, random(360), random_range(2, 3.5), {scale: 0.6, color: #F0A0FF, fade: 8});
				}
			}

			avo_shake(3, 6);
		});
		#endregion

		#region It gets solid, the way out opens and the rest flies to the middle
		timeline.at(avo_bar(bar, 2), function() {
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
			timeline.at(avo_bar(bar, 2.3) + (i - AVO_SHELL_WAY) * 0.044, function(i) {
				shell_begin();

				with (shell_get(i)) {
					if (orbiting) {
						orbiting = false;
						direction = orbit_angle + 180;
						speed = 6;
						life = 16;
					}
				}
			}, i);
		}

		//Staying inside isn't an option
		timeline.at(avo_bar(bar, 3.75), function() {
			shell_begin();

			if (array_length(shell_ring) > 0 && instance_exists(shell_ring[0])) {
				avo_ring(shell_ring[0].orbit_x, shell_ring[0].orbit_y, 16, 4, random(360), 6, 0, {scale: 0.7, color: #F0A0FF});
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
