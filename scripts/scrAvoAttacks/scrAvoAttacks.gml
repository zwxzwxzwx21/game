///All the attacks of the avoidance, one function for each part of the song
//
//Parts of the song and the bar each one starts at, use them with avo_bar:
//	scrAvoAttacks							scrAvoChorus
//	bar 0	0:00.05		intro				bar 29	0:53.59		platform and the big cherry
//	bar 1	0:01.90		3 parts				bar 31	0:57.28		circle around the player
//	scrAvoVerse								bar 33	1:00.97		Miku, get to the spots
//	bar 4	0:07.44		small shapes		bar 36	1:06.51		rain, GO!
//	bar 5	0:09.28		verse 1				bar 37	1:08.36		equalizer
//	bar 9	0:16.67		carousel			bar 39	1:12.05		slashes
//	bar 13	0:24.05		rectangles			bar 41	1:15.74		snakes
//	bar 16	0:29.59		1 2 3				bar 43	1:19.44		stopped time
//	bar 17	0:31.44		rainbow circle		scrAvoFinal
//	bar 18	0:33.28		rainbow				bar 61	1:52.67		chasing a crystal
//	bar 19	0:35.13		black and white		bar 65	2:00.05		arcade machine
//	scrAvoDrop								bar 69	2:07.44		break
//	bar 20	0:36.97		shapes, evil player	bar 70	2:09.28		big cherries
//	bar 25	0:46.20		ball in 3D			bar 77	2:22.08		Miku, split screen
//	bar 27	0:49.90		cube in 3D			bar 81	2:30.63		ending
//	scrAvoCircles
//	bar 45	1:23.13		hollow circles
//	bar 47	1:26.82		huge circle
//	bar 51	1:34.20		rows of big cherries
//	bar 53	1:37.90		shrinking circle
//	bar 59	1:48.97		the same circle, the screen gets white

///Called once by objAvoController. Time is in seconds of the song, below 0 is before it starts
function avo_build_timeline(timeline) {
	avo_part_intro(timeline);
	avo_part_three(timeline);

	//These are in scrAvoVerse
	avo_part_small(timeline);
	avo_part_verse(timeline);
	avo_part_carousel(timeline);
	avo_part_rect(timeline);
	avo_part_numbers(timeline);
	avo_part_colors(timeline);
	avo_part_rainbow(timeline);
	avo_part_mono(timeline);

	//scrAvoDrop
	avo_part_shapes(timeline);
	avo_part_evil(timeline);
	avo_part_solids(timeline);

	//scrAvoChorus
	avo_part_pre(timeline);
	avo_part_shell(timeline);
	avo_part_spots(timeline);
	avo_part_rain(timeline);
	avo_part_chorus(timeline);

	//scrAvoCircles
	avo_part_hollow(timeline);
	avo_part_moon(timeline);
	avo_part_giants(timeline);
	avo_part_lock(timeline);

	//scrAvoFinal
	avo_part_chase(timeline);
	avo_part_arcade(timeline);
	avo_part_break(timeline);
	avo_part_big(timeline);
	avo_part_split(timeline);
	avo_part_ending(timeline);
}

///Called at the beginning of every attack, true when it's the first one of its part.
//Starting in the middle of a part (F8) works because of that, the first attack prepares everything
function avo_new_part(part) {
	if (part_now == part) {
		return false;
	}

	part_now = part;

	if (!room_empty) {
		room_empty = true;
		avo_remove_platforms();
	}

	return true;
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
	intro_stopped = false;

	//A new shape out of the middle, the previous one was standing still and flies away at the normal speed
	intro_hit = function(shape, color) {
		avo_set_speed(intro_cherries, 0.5);
		intro_cherries = avo_shape_burst(shape, AVO_INTRO_X, AVO_INTRO_Y, 1, random_range(-20, 20), AVO_INTRO_SPEED * 2, AVO_INTRO_SAFE, {color: color});
		avo_shake(4, 10);
	};

	//After a death: shapes without an end
	intro_dead = function(hit) {
		if (hit) {
			intro_hit(intro_shapes[irandom(array_length(intro_shapes) - 1)], intro_colors[irandom(5)]);
			intro_stopped = false;
		} else if (!intro_stopped && frac((time - AVO_FIRST_BEAT) / AVO_INTRO_BEAT) > 0.5) {
			avo_set_speed(intro_cherries, 0);
			intro_stopped = true;
		}
	};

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

	#region Background
	timeline.during(-10, avo_bar(1) - 0.05, function() {
		if (!instance_exists(objAvoBackground)) {
			avo_background("rays");
		}
	});
	#endregion

	#region Trap
	//Going through the lowest middle platform is punished, the way leads over the left one
	timeline.during(avo_bar(-1), avo_bar(0, 3.5), function() {
		if (!intro_trap && collision_rectangle(320, 456, 479, 479, AVO_PLAYER, false, true)) {
			intro_trap = true;
			avo_spikes(320, 352, 5, 10);
		}
	});
	#endregion

	#region 4 slow hits: shapes
	//Each one is a different shape. Whoever is in the middle is inside of them
	timeline.beats(avo_bar(0), AVO_INTRO_BEAT, 5, function(i) {
		if (i < 4) {
			intro_hit(intro_shapes[i], intro_colors[i]);
		} else {
			avo_set_speed(intro_cherries, 0.5);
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
	});

	//The drop stops it on the way, only who is still outside of it gets hit by the rest
	timeline.at(avo_bar(0, 3.75), function() {
		avo_orbit(intro_ring, AVO_INTRO_X, AVO_INTRO_Y, 4, 620, 25);
		avo_shake(10, 20);
	});

	//A new color every 2 steps
	timeline.during(avo_bar(0, 3.75), avo_bar(0, 3.75) + 0.5, function(progress) {
		avo_set_color(intro_ring, avo_rainbow(progress * 25 / 2));
	});
	#endregion
}
#endregion

#region 0:01.9 - 0:07.4 Three attacks, each one is a bar long: left, right and middle
#macro AVO_BUBBLE_START 640 //Where the bubbles come from at the start and at the end
#macro AVO_BUBBLE_END 320
#macro AVO_FALL_HEIGHT 110 //The screen follows the falling player to stay around here
#macro AVO_FALL_RUN_SPEED 5 //Normally it's 3
#macro AVO_FALL_GAP 207 //Pixels between the gates
#macro AVO_GATE_GAP 48 //Half of the gap, between the middles of cherries
#macro AVO_GATE_SPEED 1.5
//Colors of the images of sprAvoBall
#macro AVO_BALL_COLORS global.avo_ball_colors
global.avo_ball_colors = [ #FF4040, #FF50FF, #4848FF, #40F0FF, #48F048, #FFF040, c_white];

#macro AVO_CHAOS_COUNT 18
#macro AVO_CHAOS_AREA [32, 32, 768, 576] //The walls of the room, so they also fly over the grey attacks

function avo_part_three(timeline) {
	#region Setup
	three_on = false;
	three_failed = false;
	three_area = undefined;
	three_scroll = 0; //How far the second attack has moved since the last new gate, only after a death
	three_waves = []; //Circles of the third attack
	three_colors = array_shuffle([0, 1, 2, 3, 4, 5, 6]); //Every circle of the last attack has a different one

	//Freezes the screen before the first of these attacks, returns if they can go on
	three_begin = function() {
		if (three_on || three_failed) {
			return three_on;
		}

		//Whoever is outside of the circle stays there and gets hit by it
		if (array_length(intro_ring) > 0 && !global.debug_god_mode && !dead
		&& point_distance(AVO_PLAYER.x, AVO_PLAYER.y, AVO_INTRO_X, AVO_INTRO_Y) > intro_ring[0].orbit_radius) {
			three_failed = true;
			return false;
		}

		three_on = true;
		avo_screen_freeze(12);
		avo_background("");
		avo_remove_platforms();
		room_empty = true;
		instance_destroy(objAvoSpike);
		return true;
	};
	#endregion

	#region Left: swimming up, away from the bubbles
	timeline.at(avo_bar(1), function() {
		if (three_begin()) {
			instance_destroy(objAvoCherry); //They stay on the picture
			three_area = avo_screen_panel(32, 256, "water");
			avo_move_player(144, 470);
		}
	});

	//The place they jump out of goes up, not their jump
	timeline.during(avo_bar(1), avo_bar(2) - 0.03, function(progress) {
		if (!three_on) {
			return;
		}

		repeat (2) {
			avo_cherry(random_range(three_area[0] + 12, three_area[2] - 12), lerp(AVO_BUBBLE_START, AVO_BUBBLE_END, (dead) ? dead_progress : progress), 90, random_range(4.5, 6.5), {grav: 0.2, sprite: sprAvoBubble, area: three_area});
		}

		//Bright when they jump, then darker and darker
		with (objAvoCherry) {
			if (sprite_index == sprAvoBubble) {
				image_index = clamp((vspeed + 5) * 0.7, 0, 6);
			}
		}
	});

	timeline.beats(avo_bar(1, 0.5), AVO_BEAT / 2, 6, function() {
		if (three_on) {
			var ring_x, ring_y;

			//Anywhere above the bubbles, but not right next to the player
			do {
				ring_x = random_range(three_area[0] + 20, three_area[2] - 20);
				ring_y = random_range(50, 330);
			} until (point_distance(ring_x, ring_y, AVO_PLAYER.x, AVO_PLAYER.y) > 120);

			avo_ring(ring_x, ring_y, 12, 6, random(30), 2.5, 0, {scale: 0.5, fade: 12, color: c_lime, area: three_area});
			avo_shake(3, 6);
		}
	});
	#endregion

	#region Right: falling through gates
	//A row of cherries that moves to the side, what leaves on one side comes back on the other.
	//"gap" is the middle of the hole after the given steps, when the player gets there
	three_gate = function(y, gap, steps) {
		var width = three_area[2] - three_area[0];
		var dir = choose(-1, 1);
		var start = gap - dir * AVO_GATE_SPEED * steps - three_area[0];

		for (var i = 0; i < 11; i++) {
			var pos = width / 11 * i;
			var dist = abs(pos - (start % width + width) % width);

			if (min(dist, width - dist) >= AVO_GATE_GAP) {
				avo_cherry(three_area[0] + pos, y, (dir > 0) ? 0 : 180, AVO_GATE_SPEED, {color: c_red, area: three_area, wrap: true});
			}
		}
	};

	//A gate and small cherries below it, they fly anywhere but only bounce off the sides
	three_floor = function(y, gap, steps) {
		var sides = [three_area[0], -infinity, three_area[2], infinity];
		three_gate(y, gap, steps);

		for (var i = 0; i < 4; i++) {
			avo_cherry(random_range(three_area[0] + 15, three_area[2] - 15), y + 65 + 26 * i, random(360), random_range(3, 4.5), {scale: 0.6, color: c_lime, area: sides, bounces: -1});
		}
	};

	timeline.at(avo_bar(2), function() {
		if (three_begin()) {
			avo_screen_freeze_panel(12);
			instance_destroy(objAvoCherry);
			three_area = avo_screen_panel(544, 768, "fall");
			avo_move_player(656, AVO_FALL_HEIGHT);
			AVO_PLAYER.run_speed = AVO_FALL_RUN_SPEED;

			//Nothing here falls, only the player does. The way between two gates are 22 steps of falling
			var side = choose(-1, 1);

			for (var i = 0; i < 4; i++) {
				three_floor(AVO_FALL_HEIGHT + 157 + AVO_FALL_GAP * i, 656 + side * ((i == 0) ? random(30) : random_range(45, 70)), 28 + 22 * i);
				side *= -1;
			}
		}
	});

	//The screen follows the player, so everything goes up instead
	timeline.during(avo_bar(2), avo_bar(3) - 0.001, function() {
		if (!three_on) {
			return;
		}

		var move = (dead) ? 7 : max(AVO_PLAYER.y - AVO_FALL_HEIGHT, 0) * 0.2;

		if (dead) {
			//New gates without an end
			three_scroll += move;

			if (three_scroll >= AVO_FALL_GAP) {
				three_scroll -= AVO_FALL_GAP;
				three_floor(room_height + 20, random_range(600, 712), 60);
			}
		}

		with (AVO_PLAYER) {
			y -= move;
			yprevious -= move;
			ysafe -= move;
		}

		with (objAvoCherry) {
			y -= move;
			visible = (y < room_height - 42);

			if (y < 42) {
				instance_destroy();
			}
		}
	});
	#endregion

	#region Middle: circles around the player that bounce
	timeline.at(avo_bar(3), function() {
		if (three_begin()) {
			avo_screen_freeze_panel(12);
			instance_destroy(objAvoCherry);
			avo_screen_panel(256, 544, "bars");
			avo_move_player(400, 304);
			AVO_PLAYER.run_speed = 3;
			AVO_PLAYER.jump_total = -1; //Infinite jump
		}
	});

	timeline.beats(avo_bar(3), AVO_BEAT, 4, function(i) {
		if (!three_on) {
			return;
		}

		var angle = random(360);
		var frame = three_colors[(dead) ? irandom(6) : i];
		var wave = [];

		for (var j = 0; j < AVO_CHAOS_COUNT; j++) {
			var cherry = avo_cherry(AVO_PLAYER.x, AVO_PLAYER.y, angle + 360 / AVO_CHAOS_COUNT * j, random_range(7, 12), {sprite: sprAvoBall, frame: frame, tint: AVO_BALL_COLORS[frame], glow: 3.3, bounces: -1, area: AVO_CHAOS_AREA});

			//It can't kill before it gets away from the player
			cherry.safe_x = cherry.x;
			cherry.safe_y = cherry.y;
			cherry.safe_radius = 80;
			cherry.image_alpha = 0;
			array_push(wave, cherry);
		}

		array_push(three_waves, wave);

		//Only after a death there are more of them, then the oldest one makes place for the new one
		if (array_length(three_waves) > 4) {
			avo_vanish(three_waves[0], 25);
			array_delete(three_waves, 0, 1);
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

			avo_screen_unfreeze(12);
			AVO_PLAYER.jump_total = 2;
			reset_jumps();
			avo_shake(6, 15);
		}
	});
	#endregion
}
#endregion
