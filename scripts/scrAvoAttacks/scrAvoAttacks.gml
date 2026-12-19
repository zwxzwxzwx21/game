///All the attacks of the avoidance, one function for each part of the song

///Called once by objAvoController. Time is in seconds of the song, below 0 is before it starts
function avo_build_timeline(timeline) {
	avo_part_intro(timeline);
}

#region 0:00 - 0:01 Random shapes, then a circle closing in on the middle
#macro AVO_INTRO_X 400
#macro AVO_INTRO_Y 352

function avo_part_intro(timeline) {
	//Shapes fly along the borders, so the only safe place is the middle
	timeline.every(-0.9, 0.5, 0.14, function(i) {
		var shapes = [
			avo_points_circle(10),
			avo_points_polygon(4, 3),
			avo_points_star(5, 2),
			avo_points_heart(14)
		];

		var colors = [c_red, c_aqua, c_yellow, c_fuchsia];
		var kind = irandom(3);
		var size = random_range(34, 46);
		var angle = random_range(-25, 25);
		var spd = random_range(8, 10);
		var opts = {color: colors[kind]};

		//Every shape comes from outside of the screen: left side, right side, top
		switch (i % 3) {
			case 0: avo_shape(shapes[kind], random_range(70, 220), -60, size, angle, 270, spd, opts); break;
			case 1: avo_shape(shapes[kind], random_range(600, 730), -60, size, angle, 270, spd, opts); break;
			case 2:
				var from_left = choose(true, false);
				avo_shape(shapes[kind], from_left ? -60 : 860, random_range(70, 110), size, angle, from_left ? 0 : 180, spd, opts);
				break;
		}

		avo_shake(3, 8);
	});

	//Two rings with the second one filling the gaps of the first, so it can't be passed through
	timeline.at(0.3, function() {
		var start_radius = 560;
		var end_radius = 175;
		var steps = 30;
		var spd = (start_radius - end_radius) / steps;

		for (var i = 0; i < 2; i++) {
			avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 48, start_radius, 3.75 * i, spd, 180, {color: c_orange, travel: steps});
		}
	});

	timeline.at(0.9, function() {
		avo_shake(8, 15);
	});

	//Clears the screen for the next attack
	timeline.at(1.2, function() {
		avo_vanish(objAvoCherry, 15);
	});
}
#endregion
