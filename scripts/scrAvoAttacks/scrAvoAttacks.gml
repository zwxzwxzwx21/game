///All the attacks of the avoidance, one function for each part of the song
//
//Parts of the song and the bar each one starts at, use them with avo_bar:
//	bar 0	0:00.05		intro				bar 45	1:23.13		hollow circles
//	bar 1	0:01.90		3 parts				bar 53	1:37.90		shrinking circle
//	bar 4	0:07.44		small shapes		bar 59	1:48.97		transition
//	bar 5	0:09.28		verse 1				bar 61	1:52.67		chase
//	bar 9	0:16.67		carousel			bar 65	2:00.05		arcade
//	bar 13	0:24.05		rectangles			bar 69	2:07.44		break
//	bar 16	0:29.59		1 2 3				bar 70	2:09.28		big cherries
//	bar 17	0:31.44		colored circle		bar 77	2:22.20		split screen
//	bar 18	0:33.28		black and white		bar 81	2:29.59		ending
//	bar 19	0:35.13		(no idea yet)
//	bar 25	0:46.20		sphere
//	bar 29	0:53.59		pre chorus
//	bar 31	0:57.28		(no idea yet)
//	bar 33	1:00.97		hardening circles
//	bar 36	1:06.51		fast bullets
//	bar 37	1:08.36		(no idea yet)

///Called once by objAvoController. Time is in seconds of the song, below 0 is before it starts
function avo_build_timeline(timeline) {
	avo_part_intro(timeline);
	avo_part_three(timeline);
}

#region 0:00 - 0:01.9 Shapes growing from the middle, then a circle closing in on it
//The middle of the map, the player has to get to the platform right below it
#macro AVO_INTRO_X 400
#macro AVO_INTRO_Y 304
#macro AVO_INTRO_SAFE 75
#macro AVO_INTRO_BEAT (AVO_BEAT / 2)
#macro AVO_INTRO_SPEED 12

//The circle starts with 12 cherries, later 10 more fill each of the 12 gaps.
//With that many it can't be passed through even when it's as big as the screen
#macro AVO_INTRO_GAPS 12
#macro AVO_INTRO_FILL 10
#macro AVO_INTRO_CLOSED 150

function avo_part_intro(timeline) {
	#region Setup
	//Only the first 4 are used, so every try looks a bit different
	intro_shapes = array_shuffle([
		avo_points_circle(15),
		avo_points_polygon(3, 5),
		avo_points_polygon(4, 4),
		avo_points_polygon(5, 3),
		avo_points_star(5, [2, 2, 1, 2, 2, 1, 2, 2, 1, 2]),
		avo_points_heart(17)
	]);

	intro_colors = array_shuffle([c_red, c_aqua, c_yellow, c_fuchsia, c_lime, c_orange]);
	intro_cherries = []; //The newest shape
	intro_ring = [];
	intro_filled = 0;
	intro_trap = false;

	//Fills the gaps of the circle until there are "count" new cherries in each one
	intro_fill = function(count) {
		while (intro_filled < count && array_length(intro_ring) > 0) {
			intro_filled++;

			var first = intro_ring[0];
			var angle = first.orbit_angle + 360 / AVO_INTRO_GAPS * intro_filled / (AVO_INTRO_FILL + 1);
			var cherries = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, AVO_INTRO_GAPS, first.orbit_radius, angle, 0, 0, {fade: 2});

			avo_orbit(cherries, AVO_INTRO_X, AVO_INTRO_Y, 0, AVO_INTRO_CLOSED, first.orbit_steps);
			intro_ring = array_concat(intro_ring, cherries);
		}
	};
	#endregion

	#region Trap
	//Going through the lowest middle platform is punished, the way leads over the left one
	timeline.during(avo_bar(-1), avo_bar(0, 3.5), function() {
		if (!intro_trap && collision_rectangle(320, 456, 479, 479, objPlayer, false, true)) {
			intro_trap = true;
			avo_spikes(320, 352, 5, 10);
		}
	});
	#endregion

	#region 4 slow hits: shapes
	//Each one is a different shape. Whoever is in the middle is inside of them
	timeline.beats(avo_bar(0), AVO_INTRO_BEAT, 5, function(i) {
		//The previous shape was standing still, now it flies away at the normal speed
		if (i > 0) {
			avo_set_speed(intro_cherries, 0.5);
		}

		if (i < 4) {
			intro_cherries = avo_shape_burst(intro_shapes[i], AVO_INTRO_X, AVO_INTRO_Y, 1, random_range(-20, 20), AVO_INTRO_SPEED * 2, AVO_INTRO_SAFE, {color: intro_colors[i]});
			avo_shake(4, 10);
		}
	});

	//Halfway to the next hit the newest shape stops
	timeline.beats(avo_bar(0) + AVO_INTRO_BEAT / 2, AVO_INTRO_BEAT, 4, function() {
		avo_set_speed(intro_cherries, 0);
	});
	#endregion

	#region 4 fast hits: the circle teleports to a smaller size on each one
	timeline.beats(avo_bar(0, 2), AVO_BEAT / 4, 4, function(i) {
		var sizes = [390, 290, 235, AVO_INTRO_CLOSED * 1.25]; //The first one doesn't even fit on the screen

		if (i == 0) {
			intro_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, AVO_INTRO_GAPS, sizes[0], 15, 0, 0, {fade: 4});
			avo_orbit(intro_ring, AVO_INTRO_X, AVO_INTRO_Y, 0);
		} else {
			avo_orbit_teleport(intro_ring, sizes[i]);
		}

		avo_shake(4, 6);
	});
	#endregion

	#region Very fast hits: it gets a bit smaller and the missing cherries appear
	timeline.at(avo_bar(0, 3), function() {
		avo_orbit(intro_ring, AVO_INTRO_X, AVO_INTRO_Y, 0, AVO_INTRO_CLOSED, 11);
	});

	timeline.during(avo_bar(0, 3), avo_bar(0, 3.5), function(progress) {
		intro_fill(ceil(progress * AVO_INTRO_FILL));
	});

	timeline.beats(avo_bar(0, 3), AVO_BEAT / 8, 4, function() {
		avo_shake(3, 4);
	});
	#endregion

	#region The closed circle turns and then bursts
	timeline.at(avo_bar(0, 3.5), function() {
		intro_fill(AVO_INTRO_FILL);
		avo_orbit_turn(intro_ring, 4);
		avo_shake(6, 10);
	});

	timeline.at(avo_bar(1), function() {
		//Everything besides the circle disappears
		with (objAvoCherry) {
			if (!orbiting) {
				avo_vanish(id, 15);
			}
		}

		avo_hide_spikes(10);
		avo_orbit(intro_ring, AVO_INTRO_X, AVO_INTRO_Y, 4, 620, 25);
		avo_shake(10, 20);
	});

	//A new color every 2 steps
	timeline.during(avo_bar(1), avo_bar(1) + 0.5, function(progress) {
		avo_set_color(intro_ring, avo_rainbow(progress * 25 / 2));
	});
	#endregion
}
#endregion

#region 0:01.9 - 0:07.4 Three attacks, each one is a bar long: left, right, and the whole room
#macro AVO_BUBBLE_START 640 //Where the bubbles come from at the start and at the end
#macro AVO_BUBBLE_END 385
#macro AVO_GATE_SPEED 5
#macro AVO_GATE_GAP 48 //Half of the gap, between the middles of cherries
#macro AVO_CHAOS_COUNT 20

function avo_part_three(timeline) {
	#region Setup
	three_on = false;
	three_failed = false;
	three_area = undefined;
	three_gap = 0;
	home_x = 400; //Where the player comes back for the last attack
	home_y = 343;

	//Freezes the screen before the first of these attacks, returns if they can go on
	three_begin = function() {
		if (three_on || three_failed) {
			return three_on;
		}

		//Whoever is outside of the circle stays there and gets hit by it
		if (array_length(intro_ring) > 0) {
			if (point_distance(objPlayer.x, objPlayer.y, AVO_INTRO_X, AVO_INTRO_Y) > AVO_INTRO_CLOSED && !global.debug_god_mode) {
				three_failed = true;
				return false;
			}

			home_x = objPlayer.x;
			home_y = objPlayer.y;
		}

		three_on = true;
		avo_screen_freeze(12);
		avo_remove_platforms();

		//They stay on the picture. The circle still bursts, but it's only an effect now
		with (objAvoCherry) {
			if (!orbiting) {
				instance_destroy();
			}
		}

		instance_destroy(objAvoSpike);
		avo_vanish(intro_ring, 20);
		return true;
	};
	#endregion

	#region Left: swimming up, away from the bubbles
	timeline.at(avo_bar(1), function() {
		if (three_begin()) {
			three_area = avo_screen_panel(32, 256, "water");
			avo_move_player(144, 470);
		}
	});

	//The place they jump out of goes up, not their jump
	timeline.during(avo_bar(1), avo_bar(2) - 0.1, function(progress) {
		if (!three_on) {
			return;
		}

		repeat (2) {
			avo_cherry(random_range(three_area[0] + 12, three_area[2] - 12), lerp(AVO_BUBBLE_START, AVO_BUBBLE_END, progress), 90, random_range(4.5, 6.5), {grav: 0.2, color: c_yellow, area: three_area});
		}
	});

	timeline.beats(avo_bar(1, 1), AVO_BEAT, 3, function() {
		if (three_on) {
			var ring_y = clamp(objPlayer.y - random_range(120, 180), 60, 300);
			avo_ring(random_range(three_area[0] + 50, three_area[2] - 50), ring_y, 6, 8, random(60), 2.5, 0, {fade: 12, color: c_lime, area: three_area});
			avo_shake(3, 6);
		}
	});
	#endregion

	#region Right: falling through gates
	//A row of cherries going up with a gap in a different place than the last one
	three_gate = function(y) {
		var left = three_area[0];
		var right = three_area[2];
		var move = choose(-1, 1) * random_range(45, 95);

		if (three_gap + move < left + 50 || three_gap + move > right - 50) {
			move *= -1;
		}

		three_gap = clamp(three_gap + move, left + 50, right - 50);

		for (var i = 0; i < 11; i++) {
			var cherry_x = lerp(left + 10, right - 10, i / 10);

			if (abs(cherry_x - three_gap) >= AVO_GATE_GAP) {
				avo_cherry(cherry_x, y, 90, AVO_GATE_SPEED, {fade: 8, color: c_red, area: three_area});
			}
		}
	};

	timeline.at(avo_bar(2), function() {
		if (three_begin()) {
			avo_vanish(objAvoCherry, 8);
			three_area = avo_screen_panel(544, 768, "fall");
			three_gap = 656;
			avo_move_player(656, 120);
			objPlayer.max_vspd = 2.5; //The gates go up, so it feels much faster

			three_gate(380);
			three_gate(522);
		}
	});

	//The next gates keep the same distance
	timeline.beats(avo_bar(2) + 0.4, 142 / AVO_GATE_SPEED / 50, 3, function() {
		if (three_on) {
			three_gate(566);
		}
	});

	//Single cherries from the sides
	timeline.beats(avo_bar(2, 0.5), AVO_BEAT, 3, function() {
		if (three_on) {
			var from_left = choose(true, false);
			avo_cherry(from_left ? three_area[0] + 10 : three_area[2] - 10, objPlayer.y + 50, from_left ? 0 : 180, 3.5, {fade: 10, color: c_lime, area: three_area});
			avo_shake(3, 6);
		}
	});
	#endregion

	#region Whole room: circles around the player that bounce
	timeline.at(avo_bar(3), function() {
		if (three_begin()) {
			avo_vanish(objAvoCherry, 8);
			avo_screen_unfreeze(12);
			avo_move_player(home_x, home_y);
			objPlayer.max_vspd = 9;
			objPlayer.jump_total = -1; //Infinite jump
		}
	});

	timeline.beats(avo_bar(3), AVO_BEAT, 4, function(i) {
		if (!three_on) {
			return;
		}

		var angle = random(360);

		for (var j = 0; j < AVO_CHAOS_COUNT; j++) {
			var cherry = avo_cherry(objPlayer.x, objPlayer.y, angle + 360 / AVO_CHAOS_COUNT * j, random_range(8, 15), {bounces: -1, color: avo_rainbow(i * 2), area: [32, 32, room_width - 32, room_height - 32]});

			//It can't kill before it gets away from the player
			cherry.safe_x = cherry.x;
			cherry.safe_y = cherry.y;
			cherry.safe_radius = 70;
			cherry.image_alpha = 0;
		}

		avo_shake(6, 10);
	});

	//They all fly away and can't kill anymore
	timeline.at(avo_bar(4), function() {
		if (three_on) {
			with (objAvoCherry) {
				harmless = true;
				bounces = 0;
				area = undefined;
				speed *= 2;
			}

			objPlayer.jump_total = 2;
			reset_jumps();
			avo_shake(6, 15);
		}
	});
	#endregion
}
#endregion
