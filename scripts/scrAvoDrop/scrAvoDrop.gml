///Attacks from 0:37 to 0:53, the list of them is at the top of scrAvoAttacks

#region 0:37.0 - 0:46.2 Traces of the player blow up, then only the moving circle is safe
#macro AVO_SAFE_RADIUS 105 //Of the moving circle
#macro AVO_TRACE_COUNT 10 //Cherries in every blown up trace of the player
#macro AVO_TRACE_SPEED 3.4
#macro AVO_TRACE_WARN 34 //The circle around a trace starts this much bigger

function avo_part_check(timeline) {
	#region Setup
	check_ring = [];
	check_x = AVO_INTRO_X;
	check_y = AVO_INTRO_Y;
	check_from = [AVO_INTRO_X, AVO_INTRO_Y]; //It moves between these two places
	check_to = [AVO_INTRO_X, AVO_INTRO_Y];

	check_begin = function() {
		if (!avo_scene(21, -1, "stars")) {
			return;
		}

		avo_flash(14);
		avo_shake(8, 15);

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		check_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 30, AVO_MONO_RADIUS, 0, 0, 0, {scale: 0.8, glow: 2.5, fade: 23});
		avo_orbit(check_ring, AVO_INTRO_X, AVO_INTRO_Y, 0);
		avo_orbit_turn(check_ring, 1.5);

		//The circle is filled with light, so it's clear that it's the place to be
		avo_draw(AVO_DEPTH_BACK, -1, function() {
			var size = (array_length(objAvoController.check_ring) > 0 && instance_exists(objAvoController.check_ring[0])) ? objAvoController.check_ring[0].orbit_radius : 0;
			gpu_set_blendmode(bm_add);
			draw_circle_color(objAvoController.check_x, objAvoController.check_y, size, #101828, #4070B0, false);
			gpu_set_blendmode(bm_normal);
		});
	};
	#endregion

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

	//The other versions to try out are in scrAvoLab
	if (AVO_V13 != 0) {
		avo_part_lab(timeline);
	} else {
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
	}
	#endregion

	#region The circle goes to another place every 2 beats, back to the middle at the end
	timeline.beats(avo_bar(21), AVO_BEAT * 2, 8, function(i) {
		check_begin();

		if (i == 0) {
			avo_orbit_radius(check_ring, AVO_SAFE_RADIUS, 20);
		}

		check_from = check_to;

		if (i == 7) {
			check_to = [AVO_INTRO_X, AVO_INTRO_Y];
		} else {
			var goal_x, goal_y, dist;

			//Not too far, the player has to keep up. The last one can't be far from the middle
			do {
				goal_x = random_range(150, 650);
				goal_y = random_range(150, 458);
				dist = point_distance(goal_x, goal_y, check_from[0], check_from[1]);
			} until (dist > 55 && dist < 90 && (i < 3 || point_distance(goal_x, goal_y, AVO_INTRO_X, AVO_INTRO_Y) < 90 * (7 - i)));

			check_to = [goal_x, goal_y];
		}

		avo_shake(3, 8);
	});

	timeline.during(avo_bar(21), avo_bar(25) - 0.03, function() {
		check_begin();

		var part = frac((time - avo_bar(21)) / (AVO_BEAT * 2));
		part = part * part * (3 - 2 * part);
		check_x = lerp(check_from[0], check_to[0], part);
		check_y = lerp(check_from[1], check_to[1], part);
		avo_orbit_move(check_ring, check_x, check_y);

		for (var i = 0; i < array_length(check_ring); i++) {
			with (check_ring[i]) {
				image_blend = make_color_hsv((other.time * 130 + i * 8.5) % 256, 190, 255);
			}
		}
	});
	#endregion

	#region Cherries that fly through the circle
	timeline.beats(avo_bar(21, 1), AVO_BEAT, 14, function(i) {
		check_begin();

		//From a random edge of the room. Later there are more of them
		var dir = random(360);
		var start_x = clamp(check_x + lengthdir_x(700, dir), 44, 756);
		var start_y = clamp(check_y + lengthdir_y(700, dir), 44, 564);
		avo_fan(start_x, start_y, (i < 7) ? 3 : 4, point_direction(start_x, start_y, check_x, check_y), (i < 7) ? 22 : 34, 4.5, {scale: 0.75, color: c_white, glow: 2});
		avo_shake(3, 6);
	});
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
