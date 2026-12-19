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

#region 0:00 - 0:01.9 Random shapes, then a circle closing in on the middle
#macro AVO_INTRO_X 400
#macro AVO_INTRO_Y 352

function avo_part_intro(timeline) {
	//Shapes fly along the borders on every half of a beat, so the only safe place is the middle
	timeline.beats(avo_bar(0), AVO_BEAT / 2, 6, function(i) {
		avo_intro_shape(random_range(70, 220), -60, 270);

		if (i % 2 == 0) {
			avo_intro_shape(random_range(600, 730), -60, 270);
		} else {
			var from_left = choose(true, false);
			avo_intro_shape(from_left ? -60 : 860, random_range(70, 110), from_left ? 0 : 180);
		}

		avo_shake(4, 10);
	});

	//Closes exactly on the last beat of the bar
	timeline.at(avo_bar(0, 3) - 0.6, function() {
		var start_radius = 560;
		var end_radius = 175;
		var steps = 30;
		var spd = (start_radius - end_radius) / steps;

		//Two rings with the second one filling the gaps of the first, so it can't be passed through
		for (var i = 0; i < 2; i++) {
			avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 48, start_radius, 3.75 * i, spd, 180, {color: c_orange, travel: steps});
		}
	});

	timeline.at(avo_bar(0, 3), function() {
		avo_shake(8, 15);
	});

	//Clears the screen for the next attack
	timeline.at(avo_bar(1), function() {
		avo_vanish(objAvoCherry, 15);
	});
}

function avo_intro_shape(x, y, dir) {
	var shapes = [
		avo_points_circle(10),
		avo_points_polygon(4, 3),
		avo_points_star(5, 2),
		avo_points_heart(14)
	];

	var colors = [c_red, c_aqua, c_yellow, c_fuchsia];
	var kind = irandom(3);
	avo_shape(shapes[kind], x, y, random_range(34, 46), random_range(-25, 25), dir, random_range(10, 13), {color: colors[kind]});
}
#endregion
