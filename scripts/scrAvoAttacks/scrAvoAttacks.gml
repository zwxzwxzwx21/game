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
