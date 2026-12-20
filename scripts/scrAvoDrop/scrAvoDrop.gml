///Attacks from 0:37 to 0:53, the list of them is at the top of scrAvoAttacks

#region 0:37.0 - 0:46.2 Traces of the player blow up, then a circle closes on a platform and rings with a gap come out of the middle
#macro AVO_PINCH_Y 340 //Top of the platform
#macro AVO_PINCH_HALF 110 //Half of the platform
#macro AVO_PINCH_FROM 330 //The circle starts this big and gets smaller on every beat
#macro AVO_PINCH_STEP 22
#macro AVO_PINCH_SHOT 4.5 //Speed of the cherries that it shoots at the player
#macro AVO_GAP_Y 230 //Middle of the rings with a gap, above the platform
#macro AVO_GAP_SPEED 3.2
#macro AVO_GAP_SIZE 32 //Half of the gap in degrees
#macro AVO_TRACE_COUNT 10 //Cherries in every blown up trace of the player
#macro AVO_TRACE_SPEED 3.4
#macro AVO_TRACE_WARN 34 //The circle around a trace starts this much bigger

function avo_part_check(timeline) {
	#region 4 beats: on every fast beat a cherry stays where the player is, on the slow beats they blow up
	trace_marks = [];

	trace_begin = function() {
		if (!avo_scene(20, -1, "stars")) {
			return;
		}

		avo_flash(14);
		avo_evaporate();
		trace_marks = [];

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		//A circle around every trace closes on it until it blows up
		avo_draw(AVO_DEPTH_BACK, -1, function() {
			var marks = objAvoController.trace_marks;
			draw_set_circle_precision(32);

			for (var i = 0; i < array_length(marks); i++) {
				var mark = marks[i];

				if (!mark.done) {
					var left = clamp((mark.blow - objAvoController.time) / (mark.blow - mark.made), 0, 1);
					draw_set_alpha(0.3 + 0.6 * (1 - left));
					draw_set_color(merge_color(c_white, mark.color, 1 - left));
					draw_circle(mark.x, mark.y, 8 + AVO_TRACE_WARN * left, true);
					draw_circle(mark.x, mark.y, 9 + AVO_TRACE_WARN * left, true);
				}
			}

			draw_set_alpha(1);
			draw_set_color(c_white);
		});
	};

	//3 traces blow up together, each group has its own color
	timeline.beats(avo_bar(20), AVO_SLOT, 9, function(i) {
		trace_begin();
		var group = min(i div 3, 2);
		var color = [ #40E0FF, #FF50E0, #FFA030][group];
		var place = avo_target();
		var cherry = avo_cherry(place.x, place.y, 0, 0, {color: color, scale: 0.8, harmless: true, dim: 0.6, glow: 1.5, trail: 0});
		array_push(trace_marks, {x: place.x, y: place.y, made: time, blow: avo_bar(20, 2.5 + 0.5 * group), group: group, color: color, cherry: cherry, done: false});
	});

	timeline.beats(avo_bar(20, 2.5), AVO_BEAT / 2, 3, function(i) {
		trace_begin();

		for (var j = 0; j < array_length(trace_marks); j++) {
			var mark = trace_marks[j];

			if (mark.group == i && !mark.done) {
				mark.done = true;
				instance_destroy(mark.cherry);
				avo_ring(mark.x, mark.y, AVO_TRACE_COUNT, 4, random(360), AVO_TRACE_SPEED, 0, {color: mark.color, scale: 0.8, glow: 2});
			}
		}
	});
	#endregion

	#region 8 beats: the player is on a platform, a circle around it gets smaller and shoots at it
	pinch_ring = [];
	pinch_goal = AVO_INTRO_X; //Where the next gap is, for the tests

	pinch_begin = function() {
		if (!avo_scene(21, 2, "stars")) {
			return;
		}

		avo_flash(14);
		avo_evaporate();
		avo_platform(AVO_INTRO_X - AVO_PINCH_HALF, AVO_INTRO_X + AVO_PINCH_HALF, AVO_PINCH_Y, #C0A0FF, true);
		avo_move_player(AVO_INTRO_X, AVO_PINCH_Y - 9);
		avo_light( #C0A0FF, [AVO_INTRO_X - AVO_PINCH_HALF, AVO_PINCH_Y, AVO_INTRO_X + AVO_PINCH_HALF, AVO_PINCH_Y + 12], [], 0.5);
		pinch_goal = AVO_INTRO_X;
		pinch_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 40, AVO_PINCH_FROM, 0, 0, 0, {scale: 0.8, color: #E8D8FF, glow: 2, fade: 12});
		avo_orbit(pinch_ring, AVO_INTRO_X, AVO_INTRO_Y, 0.6);
	};

	timeline.beats(avo_bar(21), AVO_BEAT, 8, function(i) {
		pinch_begin();
		avo_orbit_radius(pinch_ring, AVO_PINCH_FROM - AVO_PINCH_STEP * (i + 1), 10);
	});

	//From a place on the circle that goes around, at the player
	timeline.beats(avo_bar(21, 1), AVO_BEAT / 2, 14, function(i) {
		pinch_begin();
		var dir = 90 + i * 140;
		var radius = AVO_PINCH_FROM - AVO_PINCH_STEP * (i div 2 + 1.5);
		var shot_x = AVO_INTRO_X + lengthdir_x(radius, dir);
		var shot_y = AVO_INTRO_Y + lengthdir_y(radius, dir);
		avo_cherry(shot_x, shot_y, avo_aim(shot_x, shot_y), AVO_PINCH_SHOT, {color: avo_rainbow(i), scale: 0.8, glow: 2});
	});
	#endregion

	#region Then it blows up and rings with a gap come out of the middle, the gap is where to stand
	//[bar, beat, which side: -1 left, 0 middle, 1 right]
	var gaps = [[23, 0, 0], [23, 2, -1], [23, 3, 0], [24, 0, 1], [24, 1, 0], [24, 2, -1]];

	timeline.at(avo_bar(23), function() {
		pinch_begin();
		avo_orbit_release(pinch_ring, 3, 5);
		avo_flash(8);
	});

	for (var i = 0; i < array_length(gaps); i++) {
		timeline.at(avo_bar(gaps[i][0], gaps[i][1]), function(side) {
			pinch_begin();
			var gap = 270 + 38 * side;
			pinch_goal = AVO_INTRO_X + (AVO_PINCH_Y - 9 - AVO_GAP_Y) * dcos(gap) / -dsin(gap);

			for (var j = 0; j < 30; j++) {
				var dir = 12 * j;

				if (abs(angle_difference(dir, gap)) > AVO_GAP_SIZE) {
					avo_cherry(AVO_INTRO_X + lengthdir_x(8, dir), AVO_GAP_Y + lengthdir_y(8, dir), dir, AVO_GAP_SPEED, {color: #FF70C0, scale: 0.8, glow: 2});
				}
			}
		}, gaps[i][2]);
	}
	#endregion
}
#endregion

#region 0:46.2 - 0:53.6 Ball and cube in 3D, their front sides kill
#macro AVO_BALL_RADIUS 230
#macro AVO_BALL_COUNT 128
#macro AVO_BALL_TURN 0.9 //Degrees per step
#macro AVO_BALL_WAIT 0.7 //Seconds before its front can kill
#macro AVO_CUBE_SIZE 155 //Half of its edge
#macro AVO_CUBE_WAIT 0.9 //Seconds to get into the right wall before it can kill
#macro AVO_CUBE_FROM -65 //The wall that stays safe starts this far from the front, in degrees, and ends on the other side
#macro AVO_CUBE_TO 58
#macro AVO_CUBE_END (avo_bar(29) - 0.5)

function avo_part_solids(timeline) {
	#region Setup
	shape_3d = undefined; //The ball or the cube, see AvoSolid
	solid_ring = [];
	ball_turn = [0, 0, 0]; //How it turns, every time another way
	cube_roll = 0; //Which way the cube turns, 0 is up
	cube_roll_speed = 0;
	cube_twist = 0;

	ball_begin = function() {
		if (!avo_scene(25, -1, "tunnel")) {
			return;
		}

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		avo_evaporate();

		//The edge of it is a normal circle, so the player can't get out
		//Not exactly even, so it doesn't look the same every time
		var points = avo_points_ball(AVO_BALL_COUNT);

		for (var i = 0; i < AVO_BALL_COUNT; i++) {
			var point = points[i];
			var length = 0;

			for (var j = 0; j < 3; j++) {
				point[j] += random_range(-0.07, 0.07);
				length += sqr(point[j]);
			}

			for (var j = 0; j < 3; j++) {
				point[j] /= sqrt(length);
			}
		}

		shape_3d = new AvoSolid(points, AVO_INTRO_X, AVO_INTRO_Y, AVO_BALL_RADIUS, {scale: 0.6, fade: 10}, #70D8FF, #28506E);
		shape_3d.pitch = random_range(-25, 25);
		shape_3d.roll = random(360); //Which way it turns on the screen
		ball_turn = [AVO_BALL_TURN, random_range(-0.2, 0.2), random_range(-0.25, 0.25)];
		solid_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 76, 480, 0, 0, 0, {scale: 0.85, color: #A0E8FF});
		avo_orbit(solid_ring, AVO_INTRO_X, AVO_INTRO_Y, 0, AVO_BALL_RADIUS + 4, 24);
		avo_orbit_turn(solid_ring, 0.6);
	};

	cube_begin = function() {
		if (!avo_scene(27, -1, "tunnel")) {
			return;
		}

		//The same background, but with other shapes and in violet
		with (objAvoBackground) {
			if (alpha_goal == 1) {
				corners = 6;
				hue_middle = 208;
			}
		}

		avo_evaporate();
		avo_flash(10);
		avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);

		shape_3d = new AvoSolid(avo_points_cube(14), AVO_INTRO_X, AVO_INTRO_Y, AVO_CUBE_SIZE, {scale: 0.7, fade: 10}, #D070FF, #5A3A8C, true);
		solid_ring = [];

		//Up, down, left or right, but never exactly
		cube_roll = 90 * irandom(3) + random_range(-15, 15);
		cube_roll_speed = choose(-0.15, 0.15);
		cube_twist = choose(-14, 14);
	};
	#endregion

	#region Ball: cherries jump out of its front
	timeline.during(avo_bar(25), avo_bar(27) - 0.03, function() {
		ball_begin();
		shape_3d.safe = (time < avo_bar(25) + AVO_BALL_WAIT);
		shape_3d.turn(ball_turn[0], ball_turn[1], ball_turn[2]);
	});

	timeline.beats(avo_bar(25, 1), AVO_BEAT / 2, 13, function(i) {
		ball_begin();

		var count = 5;

		for (var tries = 0; tries < 200 && count > 0; tries++) {
			var spot = shape_3d.cherries[irandom(array_length(shape_3d.cherries) - 1)];

			if (spot.deep > 0.2 && point_distance(spot.x, spot.y, AVO_PLAYER.x, AVO_PLAYER.y) > 75) {
				avo_cherry(spot.x, spot.y, random(360), random_range(2, 3.5), {scale: 0.6, fade: 10, color: c_white, glow: 2});
				count--;
			}
		}
	});
	#endregion

	#region Cube: one of its walls comes from behind, goes through the front and leaves on the other side
	//Whoever gets into that wall and stays in it is safe, the other ones disappear
	timeline.during(avo_bar(27), AVO_CUBE_END - 0.01, function(progress) {
		cube_begin();

		//Slower in the first 30 steps
		var part = (progress < 0.19) ? progress * progress / 0.38 : progress - 0.095;
		part /= 0.905;
		shape_3d.safe = (time < avo_bar(27) + AVO_CUBE_WAIT);
		shape_3d.set(cube_twist * dsin(360 * part), lerp(AVO_CUBE_FROM, AVO_CUBE_TO, part), cube_roll + cube_roll_speed * 160 * progress);

		//Its edges can't be gone through, but somebody could have left before they were solid
		if (!shape_3d.safe && !shape_3d.contains(AVO_PLAYER.x, AVO_PLAYER.y)) {
			avo_strike( #D070FF);
		}
	});

	timeline.beats(avo_bar(27, 2), AVO_BEAT / 2, 9, function() {
		cube_begin();

		//The first 8 cherries are the corners
		for (var i = irandom(1); i < 8; i += 2) {
			var corner = shape_3d.cherries[i];

			if (point_distance(corner.x, corner.y, AVO_PLAYER.x, AVO_PLAYER.y) > 90) {
				avo_cherry(corner.x, corner.y, random(360), 2.6, {scale: 0.6, fade: 8, color: #FFD0FF});
			}
		}
	});
	#endregion

	#region Black squares cover the screen quickly
	timeline.at(AVO_CUBE_END, function() {
		cube_begin();
		avo_evaporate();
		avo_squares(14, 20, 1);
	});
	#endregion
}
#endregion
