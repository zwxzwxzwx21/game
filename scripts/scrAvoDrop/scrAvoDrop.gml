///Attacks from 0:37 to 0:53, the list of them is at the top of scrAvoAttacks

#region 0:37.0 - 0:46.2 Only the circle is safe, then it starts to move
#macro AVO_SAFE_RADIUS 105 //Of the moving circle

function avo_part_check(timeline) {
	#region Setup
	check_ring = [];
	check_x = AVO_INTRO_X;
	check_y = AVO_INTRO_Y;
	check_from = [AVO_INTRO_X, AVO_INTRO_Y]; //It moves between these two places
	check_to = [AVO_INTRO_X, AVO_INTRO_Y];

	check_begin = function() {
		if (!avo_scene(20, -1, "stars")) {
			return;
		}

		avo_flash(14);
		avo_evaporate();
		avo_shake(8, 15);

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		check_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 30, AVO_MONO_RADIUS, 0, 0, 0, {scale: 0.8, glow: 2.5, fade: 4});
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

	#region 4 beats: waves that only miss who is in the circle
	timeline.beats(avo_bar(20), AVO_BEAT, 4, function(i) {
		check_begin();
		avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 90, AVO_MONO_RADIUS + 5, random(4), 13, 0, {color: avo_rainbow(i * 2), glow: 2});
		avo_shake(6 + i * 2, 12);
	});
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

#region 0:46.2 - 0:53.6 Ball and cube in 3D
#macro AVO_BALL_RADIUS 230
#macro AVO_CUBE_SIZE 125 //Half of its edge

function avo_part_solids(timeline) {
	#region Setup
	shape_3d = undefined; //The ball or the cube, see AvoSolid
	solid_ring = [];

	ball_begin = function() {
		if (!avo_scene(25, -1, "tunnel")) {
			return;
		}

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		avo_evaporate();

		//The ball itself is see-through, the edge of it is a normal circle
		shape_3d = new AvoSolid(avo_points_ball(130), AVO_INTRO_X, AVO_INTRO_Y, AVO_BALL_RADIUS, {scale: 0.6, color: #60D0FF, fade: 25});
		shape_3d.safe = true;
		solid_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 76, 480, 0, 0, 0, {scale: 0.85, color: #A0E8FF});
		avo_orbit(solid_ring, AVO_INTRO_X, AVO_INTRO_Y, 0, AVO_BALL_RADIUS + 4, 24);
		avo_orbit_turn(solid_ring, 0.6);
	};

	cube_begin = function() {
		if (!avo_scene(27, -1, "tunnel")) {
			return;
		}

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		avo_evaporate();
		avo_flash(10);
		shape_3d = new AvoSolid(avo_points_cube(10), AVO_INTRO_X, AVO_INTRO_Y, AVO_CUBE_SIZE, {scale: 0.7, color: #FFB040, fade: 20});
		shape_3d.safe = true;
		solid_ring = [];
	};
	#endregion

	#region Ball: cherries jump out of its front
	timeline.during(avo_bar(25), avo_bar(27) - 0.03, function() {
		ball_begin();
		shape_3d.turn(1.6, 0.35, 0.2);
	});

	timeline.beats(avo_bar(25, 1), AVO_BEAT / 2, 13, function(i) {
		ball_begin();

		var count = 9;

		for (var tries = 0; tries < 200 && count > 0; tries++) {
			var spot = shape_3d.cherries[irandom(array_length(shape_3d.cherries) - 1)];

			if (spot.deep > 0.2 && point_distance(spot.x, spot.y, AVO_PLAYER.x, AVO_PLAYER.y) > 75) {
				avo_cherry(spot.x, spot.y, random(360), random_range(2, 3.5), {scale: 0.6, fade: 10, color: c_white, glow: 2});
				count--;
			}
		}

		avo_shake(3, 6);
	});
	#endregion

	#region Cube: its edges go through the player
	timeline.during(avo_bar(27), avo_bar(28, 2) - 0.03, function(progress) {
		cube_begin();
		shape_3d.safe = (progress < 0.18);
		shape_3d.turn(0.9, 0.7, 0.25);

		for (var i = 0; i < array_length(shape_3d.cherries); i++) {
			with (shape_3d.cherries[i]) {
				image_blend = (harmless) ? #FFB040 : #FF3030;
			}
		}
	});

	timeline.beats(avo_bar(27, 1), AVO_BEAT, 5, function() {
		cube_begin();

		//The first 8 cherries are the corners
		for (var i = 0; i < 8; i++) {
			var corner = shape_3d.cherries[i];

			if (point_distance(corner.x, corner.y, AVO_PLAYER.x, AVO_PLAYER.y) > 75) {
				avo_fan(corner.x, corner.y, 2, random(360), 90, 2.8, {scale: 0.6, fade: 8, color: #FFF0A0});
			}
		}

		avo_shake(5, 8);
	});
	#endregion

	#region Black squares cover the screen
	timeline.at(avo_bar(28, 2), function() {
		cube_begin();
		avo_evaporate();
		avo_shake(6, 15);
	});

	timeline.at(avo_bar(28, 2.25), function() {
		cube_begin();
		avo_squares(34, 8, 1);
	});
	#endregion
}
#endregion
