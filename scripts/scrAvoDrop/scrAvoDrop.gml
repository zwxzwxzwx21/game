///Attacks from 0:37 to 0:53, the list of them is at the top of scrAvoAttacks

#region 0:37.0 - 0:38.8 Big black and white shapes blow up, only the right color of the player helps
#macro AVO_SHAPES_SIZE 114
#macro AVO_SHAPES_SPEED 4

function avo_part_shapes(timeline) {
	//The other versions of this attack to try out are in scrAvoLab
	if (AVO_V13 != 0) {
		avo_part_lab(timeline);
		return;
	}

	#region Setup
	shapes_list = [];

	shapes_begin = function() {
		var side = mono_side ?? 1; //The same color as in the attack before

		if (!avo_scene(20, -1, "stripes")) {
			return;
		}

		avo_flash(14);
		avo_evaporate();
		shapes_list = [];

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		if (!dead) {
			avo_mono(side);
		}
	};
	#endregion

	//4 of them appear at once, 2 white and 2 black
	timeline.beats(avo_bar(20), AVO_SLOT * 3, 3, function(i) {
		shapes_begin();
		var shapes = array_shuffle([avo_points_polygon(3, 10), avo_points_polygon(4, 8), avo_points_star(5, 4), avo_points_circle(36)]);
		var sides = array_shuffle([0, 0, 1, 1]);

		//One in every quarter of the room, a part of it can be outside
		for (var j = 0; j < 4; j++) {
			var place_x = 200 + 400 * (j % 2) + random_range(-130, 130);
			var place_y = 152 + 304 * (j div 2) + random_range(-95, 95);
			var angle = random(360);
			var cherries = avo_shape(shapes[j], place_x, place_y, AVO_SHAPES_SIZE, angle, 0, 0, {
				color: (sides[j] == 1) ? c_white : c_black, outline: (sides[j] == 1) ? #202020 : #F0F0F0,
				scale: 0.75, harmless: true, dim: 0.8, trail: 0, area: [-300, -300, 1100, 908]
			});
			array_push(shapes_list, {x: place_x, y: place_y, points: shapes[j], angle: angle, side: sides[j], group: i, cherries: cherries});
		}
	});

	//The ones that wait blink on every sixteenth
	timeline.beats(avo_bar(20), AVO_SLOT, 8, function() {
		shapes_begin();

		for (var j = 0; j < array_length(shapes_list); j++) {
			for (var k = 0; k < array_length(shapes_list[j].cherries); k++) {
				with (shapes_list[j].cherries[k]) {
					dim = 0.8;
				}
			}
		}
	});

	timeline.during(avo_bar(20), avo_bar(20, 3), function() {
		for (var j = 0; j < array_length(shapes_list); j++) {
			for (var k = 0; k < array_length(shapes_list[j].cherries); k++) {
				with (shapes_list[j].cherries[k]) {
					dim = max(dim - 0.1, 0.4);
				}
			}
		}
	});

	//They blow up on beats 2, 2.5 and 3
	timeline.beats(avo_bar(20, 2), AVO_BEAT / 2, 3, function(i) {
		shapes_begin();

		with (objAvoBackground) {
			pulse = 1;
		}

		for (var j = 0; j < array_length(shapes_list); j++) {
			var bomb = shapes_list[j];

			if (bomb.group == i) {
				for (var k = 0; k < array_length(bomb.cherries); k++) {
					instance_destroy(bomb.cherries[k]);
				}

				avo_shape_burst(bomb.points, bomb.x, bomb.y, AVO_SHAPES_SIZE, bomb.angle, AVO_SHAPES_SPEED, 0, {side: bomb.side, scale: 0.75});
			}
		}
	});

	//The next attack has no colors, so nothing can stay
	timeline.at(avo_bar(21) - 0.03, function() {
		avo_evaporate();
	});
}
#endregion

#region 0:38.8 - 0:46.2 The circle from "two players" turns twice as fast and the evil player on the other side of the line shoots
#macro AVO_EVIL_TURN (AVO_CAROUSEL_TURN * 2) //Degrees per step
#macro AVO_EVIL_SPEED 9 //Of its shots
#macro AVO_EVIL_SPREAD 30 //Degrees to both sides
#macro AVO_EVIL_ROT 3 //Seconds until a cherry behind a player is rotten
#macro AVO_EVIL_BEHIND 36 //Pixels between a player and the cherry that appears behind it

function avo_part_evil(timeline) {
	#region Setup
	evil_traps = []; //Places of the cherries behind the player, the ones of the evil player are on the other side

	evil_begin = function() {
		if (!avo_scene(21, -1, "evil")) {
			return;
		}

		avo_flash(14);
		avo_shake(8, 15);
		avo_evaporate();
		evil_traps = [];
		avo_move_player(AVO_INTRO_X - 100, AVO_INTRO_Y);
		carousel_make(AVO_EVIL_TURN, {main: #181028, moving: #D8F4FF, lights: [ #30E8FF, #9060FF]}); //Dark, not white like in "two players"

		avo_draw(AVO_DEPTH_BACK, -1, function() {
			if (!objAvoController.dead && instance_exists(AVO_PLAYER)) {
				var evil_x = room_width - AVO_PLAYER.x;
				var evil_y = room_height - AVO_PLAYER.y;
				gpu_set_blendmode(bm_add);
				//Its light grows until it shoots on the next beat
				draw_circle_color(evil_x, evil_y, 28 + 18 * frac((objAvoController.time - AVO_FIRST_BEAT) / AVO_BEAT), #C02040, c_black, false);
				gpu_set_blendmode(bm_normal);

				//White outline around a red player, it has to be visible on every background
				gpu_set_fog(true, c_white, 0, 0);

				for (var i = 0; i < 360; i += 45) {
					draw_sprite_ext(AVO_PLAYER.sprite_index, AVO_PLAYER.image_index, evil_x + lengthdir_x(2, i), evil_y + lengthdir_y(2, i), -AVO_PLAYER.xscale, -AVO_PLAYER.image_yscale, 0, c_white, 1);
				}

				gpu_set_fog(true, #E01030, 0, 0);
				draw_sprite_ext(AVO_PLAYER.sprite_index, AVO_PLAYER.image_index, evil_x, evil_y, -AVO_PLAYER.xscale, -AVO_PLAYER.image_yscale, 0, c_white, 1);
				gpu_set_fog(false, c_white, 0, 0);
			}
		});
	};

	evil_shoot = function() {
		var evil_x = room_width - AVO_PLAYER.x;
		var evil_y = room_height - AVO_PLAYER.y;
		var dir = avo_aim(evil_x, evil_y);
		var count = irandom_range(3, 5);

		//Every shot has its own part of the spread, so there is always a way between them
		for (var i = 0; i < count; i++) {
			var off = lerp(-AVO_EVIL_SPREAD, AVO_EVIL_SPREAD, (i + random_range(0.2, 0.8)) / count);
			avo_cherry(evil_x, evil_y, dir + off, AVO_EVIL_SPEED, {color: #FF5070, outline: c_black, scale: 0.375, glow: 2.5, fade: 3});
		}

		avo_shake(2, 5);
	};

	//A cherry stays behind both players, they get to them again when the circle turns
	evil_trap = function() {
		var dir = point_direction(AVO_INTRO_X, AVO_INTRO_Y, AVO_PLAYER.x, AVO_PLAYER.y) - 90;
		var far = AVO_EVIL_BEHIND;
		var trap_x, trap_y, near;

		//Further when one is already there, so two of them never look like one
		do {
			trap_x = AVO_PLAYER.x + lengthdir_x(far, dir);
			trap_y = AVO_PLAYER.y + lengthdir_y(far, dir);
			near = false;

			for (var i = 0; i < array_length(evil_traps); i++) {
				var trap = evil_traps[i];
				near = near || point_distance(trap_x, trap_y, trap[0], trap[1]) < 30 || point_distance(trap_x, trap_y, room_width - trap[0], room_height - trap[1]) < 30;
			}

			far += 10;
		} until (!near || far > 150);

		array_push(evil_traps, [trap_x, trap_y]);

		//The same sprite as the red ones of the first attacks, its images go from a fresh one to a rotten one
		var opts = {sprite: sprAvoBubble, frame: 1, tint: #FF2030, scale: 0.9, glow: 2, fade: 14, trail: 0};
		avo_cherry(trap_x, trap_y, 0, 0, opts).born = time;
		avo_cherry(room_width - trap_x, room_height - trap_y, 0, 0, opts).born = time;
	};
	#endregion

	timeline.during(avo_bar(21), avo_bar(25) - 0.03, function() {
		evil_begin();
		carousel_step();

		with (objAvoCherry) {
			if (sprite_index == sprAvoBubble && vanish == 0) {
				image_index = min(1 + 5 * (other.time - born) / AVO_EVIL_ROT, 6);
			}
		}
	});

	timeline.beats(avo_bar(21), AVO_BEAT, 16, function() {
		evil_begin();

		with (objAvoBackground) {
			evil_color++;
			pulse = 1;
		}
	});

	timeline.beats(avo_bar(21), AVO_BEAT / 2, 32, function() {
		evil_begin();
		carousel_blink();
	});

	//On every beat. Not on the first one, the player has just been moved to another place
	timeline.beats(avo_bar(21, 1), AVO_BEAT, 7, function() {
		evil_begin();
		evil_shoot();
	});

	//Then on every second one, there are already a lot of cherries in the circle
	timeline.beats(avo_bar(23), AVO_BEAT * 2, 4, function() {
		evil_begin();
		evil_shoot();
	});

	//Two times on every beat
	timeline.beats(avo_bar(21, 0.5), AVO_BEAT / 2, 29, function() {
		evil_begin();
		evil_trap();
	});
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
