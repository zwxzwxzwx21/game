///Attacks from 1:23 to 1:53, the list of them is at the top of scrAvoAttacks

#region 1:23.1 - 1:26.8 Four hollow circles and one around the player
#macro AVO_HOLLOW_RADIUS 46
#macro AVO_HOLLOW_X 336 //How far their middles are from the middle of the room
#macro AVO_HOLLOW_Y 240
#macro AVO_HOLLOW_FAST 11 //Speed of the first circles that they shoot
#macro AVO_HOLLOW_SHOTS 9 //Cherries in every one of them, one flies straight at the player
#macro AVO_HOLLOW_SHAPE 11 //Speed of the big shapes that come out of them
#macro AVO_HOLLOW_BEATS [4203, 4208, 4214, 4220] //Frames of these shapes, tapped in the game
#macro AVO_GUARD_RADIUS 115 //Circle around the player
#macro AVO_GUARD_NEAR 72 //Before it's a circle they fly around the player this far from them
#macro AVO_GUARD_FAR 215
#macro AVO_GUARD_COUNT 56
#macro AVO_GUARD_SCALE 0.62
#macro AVO_GUARD_SHOT 43 //Speed of the cherries that it shoots, they slow down right away
#macro AVO_GUARD_SHOT_SLOW 1.75 //To this speed, all of them the same, so they stay a square
#macro AVO_GUARD_SHOT_COLORS [ #40FF60, #4098FF]
#macro AVO_CORE_COLOR #B0B0C8
#macro AVO_CORE_START 0.045 //Size of the cherry in the middle, its sprite is 20 times as big as the normal one
#macro AVO_CORE_SMALL 0.18 //When the whole circle is inside of it
#macro AVO_CORE_FULL (AVO_MOON_BIG / 210) //On the last flash it's as big as the red ring
#macro AVO_SWAP_STEPS 11 //The circles in the corners change places in this many steps
#macro AVO_GUARD_RUSH 4 //They start this many steps before the beat, so the circle is there exactly on it

function avo_part_hollow(timeline) {
	#region Setup
	hollow = []; //{x, y, cherries} of every circle
	guard = []; //The circle around the player
	guard_from = 0; //How many of the circles have already sent their part of it
	guard_angle = 0; //It turns slowly
	guard_first = irandom(1); //This color makes its half of the circle first and also flies into the middle first, 0 is black and 1 is white
	hollow_shapes = [];
	guard_stopped = false; //In the second part the circle doesn't follow the player anymore
	guard_x = AVO_INTRO_X;
	guard_y = AVO_INTRO_Y;
	core = noone; //The cherry that eats the circle
	core_goal = 0; //Its size
	core_flash = 0;
	core_step = -1;

	///Corners from 0 against the clock: right upper, left upper, left lower, right lower
	hollow_corner = function(corner) {
		return [AVO_INTRO_X + sign(dcos(45 + 90 * corner)) * AVO_HOLLOW_X, AVO_INTRO_Y - sign(dsin(45 + 90 * corner)) * AVO_HOLLOW_Y];
	};

	hollow_make = function(index) {
		if (array_length(hollow) > index) {
			return;
		}

		//The ones before it have to exist too, the song could have been started in the middle of it
		if (index > 0) {
			hollow_make(index - 1);
		}

		//In the corners, against the clock from the right upper one
		var corner = hollow_corner(index);
		hollow[index] = {x: corner[0], y: corner[1], cherries: []};

		var circle = hollow[index];
		circle.cherries = avo_ring(circle.x, circle.y, 14, 10, 0, 0, 0, {scale: 0.85, color: #FF9030, glow: 2, fade: 6});
		avo_orbit(circle.cherries, circle.x, circle.y, 2, AVO_HOLLOW_RADIUS, 12);
	};

	///One of the circles sends its black and white cherries. All of them together are a wide ring around the player,
	//each one has its own speed and distance
	guard_send = function() {
		if (guard_from >= 4) {
			return;
		}

		hollow_make(guard_from);
		var from = hollow[guard_from];
		var count = AVO_GUARD_COUNT / 4;

		for (var i = 0; i < count; i++) {
			var cherry = avo_cherry(from.x, from.y, 0, 0, {scale: AVO_GUARD_SCALE, side: (i % 2 == 0) ? guard_first : 1 - guard_first, glow: 2, dim: random_range(0.45, 0.75)});
			avo_orbit([cherry], AVO_PLAYER.x, AVO_PLAYER.y, random_range(3, 9), lerp(AVO_GUARD_NEAR, AVO_GUARD_FAR, (i + random(1)) / count), irandom_range(8, 13));
			cherry.orbit_keep = true; //The player can be next to a wall
			cherry.ring_half = i % 2; //0 is the color that goes first
			cherry.ring_place = -1; //Which place on the circle it has, -1 is none
			cherry.ring_sort = 0;
			cherry.ring_enter = false; //Is it flying into the middle
			cherry.ring_speed = 0;
			cherry.ring_spread = random_range(-170, 170); //So they don't come in one line
			array_push(guard, cherry);
		}

		guard_from++;
	};

	///All of one color get a place on the circle, half 0 goes first. Everyone takes the closest one, so nobody has to fly through the others
	guard_join = function(half) {
		var cherries = [];
		var places = [];

		for (var i = 0; i < AVO_GUARD_COUNT; i++) {
			if ((i div 2) % 2 == half) {
				array_push(places, i);
			}
		}

		for (var i = 0; i < array_length(guard); i++) {
			if (guard[i].ring_place < 0 && guard[i].ring_half == half) {
				guard[i].ring_sort = (((guard[i].orbit_angle - guard_angle) % 360) + 360) % 360;
				array_push(cherries, guard[i]);
			}
		}

		array_sort(cherries, function(a, b) {
			return sign(a.ring_sort - b.ring_sort);
		});

		var count = array_length(places);
		var best = 0;
		var best_way = infinity;

		if (array_length(cherries) < count) {
			return;
		}

		for (var shift = 0; shift < count; shift++) {
			var way = 0;

			for (var i = 0; i < count; i++) {
				way += abs(angle_difference(cherries[i].ring_sort, 360 / AVO_GUARD_COUNT * places[(i + shift) % count]));
			}

			if (way < best_way) {
				best_way = way;
				best = shift;
			}
		}

		for (var i = 0; i < count; i++) {
			var cherry = cherries[i];
			cherry.ring_place = places[(i + best) % count];
			cherry.dim = 0.7;
			avo_orbit_radius([cherry], AVO_GUARD_RADIUS, 5);
		}

		//The rest moves away from the circle, so the gaps in it can be seen
		for (var i = 0; i < array_length(guard); i++) {
			if (guard[i].ring_place < 0) {
				avo_orbit_radius([guard[i]], max(guard[i].orbit_radius, random_range(AVO_GUARD_RADIUS + 45, AVO_GUARD_FAR)), 5);
			}
		}
	};

	hollow_begin = function() {
		if (!avo_scene(45, -1, "night")) {
			return;
		}

		avo_flash(10);
		avo_vanish(objAvoCherry, 10);
		hollow_shapes = array_shuffle([avo_points_polygon(3, 7), avo_points_polygon(4, 5), avo_points_polygon(5, 4), avo_points_star(5, 2), avo_points_heart(22)]);

		//The circle around the player only lets its own color through, they change it by shooting
		if (time < avo_bar(46, 2) - 0.02) {
			avo_mono(irandom(1));
		}

		if (started_here) {
			//Not where the big cherry is going to be
			avo_move_player((time > avo_bar(46, 1)) ? 622 : AVO_INTRO_X, AVO_INTRO_Y);
		}
	};

	///The circle gets bigger for a moment
	hollow_pulse = function(index) {
		for (var i = 0; i < array_length(hollow[index].cherries); i++) {
			with (hollow[index].cherries[i]) {
				image_xscale = 1.35;
			}
		}
	};

	//Every circle shoots, not from a place next to the player
	hollow_shoot = function() {
		for (var i = 0; i < array_length(hollow); i++) {
			if (point_distance(hollow[i].x, hollow[i].y, AVO_PLAYER.x, AVO_PLAYER.y) >= 100) {
				avo_ring(hollow[i].x, hollow[i].y, AVO_HOLLOW_SHOTS, 0, avo_aim(hollow[i].x, hollow[i].y), AVO_HOLLOW_FAST, 0, {scale: 0.7, color: #FF9030, glow: 2});
			}
		}
	};
	#endregion

	timeline.during(avo_bar(45), avo_bar(47) - 0.03, function() {
		hollow_begin();

		for (var i = 0; i < array_length(hollow); i++) {
			for (var j = 0; j < array_length(hollow[i].cherries); j++) {
				with (hollow[i].cherries[j]) {
					image_xscale = approach(image_xscale, 0.85, 0.05);
				}
			}
		}

		//The black and white ones follow the player. When it's their time, they rush to their places on the circle
		if (!guard_stopped) {
			guard_x = AVO_PLAYER.x;
			guard_y = AVO_PLAYER.y;
		}

		var turn = (guard_stopped) ? 0 : 1.2;
		avo_orbit_move(guard, guard_x, guard_y);
		guard_angle += turn;

		for (var i = 0; i < array_length(guard); i++) {
			with (guard[i]) {
				image_xscale = approach(image_xscale, AVO_GUARD_SCALE, 0.05);

				if (ring_place >= 0) {
					orbit_turn = 0;
					orbit_turn_goal = 0;
					orbit_angle += turn + angle_difference(other.guard_angle + 360 / AVO_GUARD_COUNT * ring_place, orbit_angle + turn) * 0.4;
				} else {
					orbit_angle += ring_spread * 0.15;
					ring_spread *= 0.85;
				}
			}
		}
	});

	#region Bar 45, everything is on the rhythm that was tapped in the game (frames 4156 - 4234)
	//4 beats: a circle in every corner. Every one sends black and white cherries to the player right before the next beat
	timeline.beats(avo_bar(45), AVO_SLOT, 4, function(i) {
		hollow_begin();
		hollow_make(i);
	});

	timeline.beats(avo_bar(45, 0.125), AVO_SLOT, 4, function() {
		hollow_begin();
		guard_send();
	});

	//3 fast beats: very fast circles out of all of them
	timeline.beats(avo_bar(45, 1), AVO_SLOT / 2, 3, function() {
		hollow_begin();

		for (var i = 0; i < 4; i++) {
			hollow_make(i);
			hollow_pulse(i);
		}

		hollow_shoot();
	});

	//2 beats (tapped on 4201 and 4215): first one color makes a circle with gaps, two and two, then the other one fills it.
	//These are the only two shakes of the attack
	timeline.beats(avo_bar(45, 2) - AVO_GUARD_RUSH / AVO_FPS, AVO_SLOT * 2, 2, function(i) {
		hollow_begin();

		repeat (4) {
			guard_send();
		}

		guard_join(i);
	});

	timeline.beats(avo_bar(45, 2), AVO_SLOT * 2, 2, function() {
		hollow_begin();
		avo_shake(5, 7);
	});

	//4 beats: a big shape comes out of every circle, the circles stay
	for (var i = 0; i < 4; i++) {
		timeline.at(avo_frame(AVO_HOLLOW_BEATS[i]), function(i) {
			hollow_begin();
			hollow_make(3);

			var index = [0, 2, 1, 3][i];
			hollow_pulse(index);
			//They start as big as the circle, so they are seen right on the beat
			avo_shape_burst(hollow_shapes[i], hollow[index].x, hollow[index].y, AVO_HOLLOW_RADIUS, random(360), AVO_HOLLOW_SHAPE, 60, {scale: 0.85, color: #FF6A28, glow: 2});
		}, i);
	}

	//4 fast beats: the circle shoots 4 cherries outwards, a square that starts with one going straight up. On every beat it's turned
	//a bit more, so all 16 go in different directions. They slow down quickly and then bounce around
	timeline.beats(avo_bar(45, 3), AVO_SLOT / 2, 4, function(i) {
		hollow_begin();

		for (var j = 0; j < 4; j++) {
			var dir = 90 + 22.5 * i + 90 * j;

			//The circle gets thicker where it shoots
			for (var k = 0; k < array_length(guard); k++) {
				if (abs(angle_difference(guard[k].orbit_angle, dir)) < 12) {
					guard[k].image_xscale = 1.1;
				}
			}

			//When the player is next to a wall, a part of the circle is behind it. Those cherries start at the wall and bounce back into the room.
			//They can't kill right next to the player
			var from_x = clamp(guard_x + lengthdir_x(AVO_GUARD_RADIUS, dir), 32, 768);
			var from_y = clamp(guard_y + lengthdir_y(AVO_GUARD_RADIUS, dir), 32, 576);
			var shot = avo_cherry(from_x, from_y, dir, AVO_GUARD_SHOT, {scale: 0.75, color: AVO_GUARD_SHOT_COLORS[i % 2], outline: #102040, glow: 2, drag: 4, speed_min: AVO_GUARD_SHOT_SLOW, bounces: -1, area: [32, 32, 768, 576]});
			shot.safe_x = AVO_PLAYER.x;
			shot.safe_y = AVO_PLAYER.y;
			shot.safe_radius = 60;
		}
	});
	#endregion

	#region Bar 46, tapped as 1 - 3 - 1 - 2 - 2 and then 8 beats (frames 4249 - 4334)
	guard_stop = function() {
		if (guard_stopped) {
			return;
		}

		guard_stopped = true;

		//The song was started after that
		if (array_length(guard) == 0) {
			guard_x = AVO_INTRO_X;
			guard_y = AVO_INTRO_Y;
		}
	};

	///The cherry in the middle of the stopped circle, it never kills
	core_make = function() {
		if (instance_exists(core)) {
			return;
		}

		guard_stop();
		core_goal = (array_length(guard) > 0) ? AVO_CORE_START : AVO_CORE_SMALL;
		core = avo_cherry(guard_x, guard_y, 0, 0, {sprite: sprAvoCherryBig, scale: 0.015, color: AVO_CORE_COLOR, glow: 1.5, trail: 0, harmless: true, dim: 0.6});
		core.depth = layer_get_depth("Player") + 5; //The player and the small cherries are always seen in front of it
	};

	//1 - 3 - 1: circles out of all four corners again. On the last one the circle around the player stops
	var shots = [0, 0.25, 0.375, 0.5, 0.75];

	for (var i = 0; i < 5; i++) {
		timeline.at(avo_bar(46, shots[i]), function(i) {
			hollow_begin();
			hollow_make(3);

			for (var j = 0; j < 4; j++) {
				hollow_pulse(j);
			}

			hollow_shoot();

			if (i == 4) {
				guard_stop();
			}
		}, i);
	}

	//2 - 2: all cherries of the first color fly into the middle and are there on the next beat, then the other color does the same
	timeline.beats(avo_bar(46, 1), AVO_SLOT * 2, 2, function(i) {
		hollow_begin();
		core_make();

		for (var j = 0; j < array_length(guard); j++) {
			with (guard[j]) {
				if (!ring_enter && (i == 1 || ring_half == 0)) {
					ring_enter = true;
					orbit_steps = 0;
				}
			}
		}
	});

	timeline.during(avo_bar(46, 1), avo_bar(47) - 0.03, function(progress) {
		hollow_begin();
		core_make();

		var swept = undefined; //One of those that are flying in, all of them are equally far from the middle

		for (var i = array_length(guard) - 1; i >= 0; i--) {
			var cherry = guard[i];

			if (!cherry.ring_enter) {
				continue;
			}

			cherry.ring_speed += 6;
			cherry.orbit_radius -= cherry.ring_speed;
			swept ??= {side: cherry.side, from: cherry.orbit_radius + cherry.ring_speed, to: cherry.orbit_radius};

			//It's inside, the one in the middle grows a bit
			if (cherry.orbit_radius < 12) {
				instance_destroy(cherry);
				array_delete(guard, i, 1);
				core_goal += (AVO_CORE_SMALL - AVO_CORE_START) / AVO_GUARD_COUNT;
				core.image_xscale += 0.006;
			}
		}

		//Close to the middle they are so fast that they could jump over the player, and there is no gap to go through anymore
		if (swept != undefined && swept.side != mono_side && instance_exists(objPlayer)) {
			var dist = point_distance(guard_x, guard_y, objPlayer.x, objPlayer.y);

			//A bit more on both sides, because the player also moves between two steps
			if (dist < min(swept.from, 80) + 10 && dist > swept.to - 10) {
				kill_player();
			}
		}

		core_flash = max(core_flash - 0.14, 0);
		core.image_xscale += (core_goal - core.image_xscale) * 0.35;
		core.image_yscale = core.image_xscale;
		core.image_blend = merge_color(merge_color(AVO_CORE_COLOR, #5078FF, progress), c_white, 0.8 * core_flash);
	});

	//8 beats: on every second one the big cherry flashes with the red ring and grows, and the circles in the corners go to the next corner.
	//It goes to the middle of the room, the next flash is the huge circle of the next attack
	timeline.during(avo_bar(46, 2), avo_bar(47) - 0.03, function() {
		hollow_begin();
		hollow_make(3);
		core_make();

		var beats = (time - avo_bar(46, 2)) / (AVO_BEAT / 2);
		var step = clamp(floor(beats), 0, 3);

		if (step != core_step) {
			core_step = step;
			core_flash = 1;
			core_goal = lerp(AVO_CORE_SMALL, AVO_CORE_FULL, (step + 1) / 4);
		}

		var way = clamp(beats / 3, 0, 1);
		way = way * way * (3 - 2 * way);
		core.x = lerp(guard_x, AVO_INTRO_X, way);
		core.y = lerp(guard_y, AVO_INTRO_Y, way);
		avo_orbit_move(guard, core.x, core.y);

		var part = clamp((beats - step) * (AVO_BEAT / 2) * AVO_FPS / AVO_SWAP_STEPS, 0, 1);
		part = part * part * (3 - 2 * part);

		for (var i = 0; i < 4; i++) {
			var from = hollow_corner(i + step);
			var to = hollow_corner(i + step + 1);
			var circle = hollow[i];
			var old_x = circle.x;
			var old_y = circle.y;
			circle.x = lerp(from[0], to[0], part);
			circle.y = lerp(from[1], to[1], part);
			avo_orbit_move(circle.cherries, circle.x, circle.y);

			//They are so fast that they could jump over the player between two steps
			var moved = point_distance(old_x, old_y, circle.x, circle.y);

			if (moved > 20 && instance_exists(objPlayer)) {
				var along = clamp(dot_product(objPlayer.x - old_x, objPlayer.y - old_y, circle.x - old_x, circle.y - old_y) / sqr(moved), 0, 1);

				if (point_distance(objPlayer.x, objPlayer.y, lerp(old_x, circle.x, along), lerp(old_y, circle.y, along)) < AVO_HOLLOW_RADIUS) {
					kill_player();
				}
			}
		}
	});

	//Red line where the huge circle is going to appear, whoever stays inside dies
	timeline.at(avo_bar(46, 2), function() {
		hollow_begin();
		avo_mono(undefined); //The circle around the player is gone

		avo_draw(AVO_DEPTH_FRONT, 48, function() {
			draw_set_color(merge_color( #FF4060, c_white, 0.6 * objAvoController.core_flash));
			draw_set_alpha(0.25 + 0.75 * objAvoController.core_flash);

			for (var dir = 0; dir < 360; dir += 12) {
				draw_line_width(AVO_INTRO_X + lengthdir_x(AVO_MOON_BIG, dir), AVO_INTRO_Y + lengthdir_y(AVO_MOON_BIG, dir), AVO_INTRO_X + lengthdir_x(AVO_MOON_BIG, dir + 7), AVO_INTRO_Y + lengthdir_y(AVO_MOON_BIG, dir + 7), 4);
			}
		});
	});
	#endregion
}
#endregion

#region 1:26.8 - 1:32.4 One huge circle that goes around the screen and ends as a fountain
#macro AVO_MOON_BIG 205 //Radius at the start
#macro AVO_MOON_SMALL 125 //Radius after it gets smaller
#macro AVO_MOON_LEFT 165 //Where it goes up, it goes down in the same place on the other side

function avo_part_moon(timeline) {
	#region Setup
	moon = []; //Cherries of the circle
	moon_x = AVO_INTRO_X;
	moon_y = AVO_INTRO_Y;
	moon_radius = AVO_MOON_BIG;

	moon_begin = function() {
		if (!avo_scene(47, -1, "stars")) {
			return;
		}

		avo_flash(16);
		avo_vanish(objAvoCherry, 10);

		if (started_here) {
			avo_move_player(70, 110);
		}

		//Full of cherries, so it can't be gone through. They are further apart when it's big
		for (var i = 0; i < 5; i++) {
			var count = 12 + 12 * i;
			var ring = avo_ring(moon_x, moon_y, count, moon_radius * (i + 1) / 5, 7 * i, 0, 0, {scale: 1.3 - 0.06 * i, color: make_color_hsv(150 + 12 * i, 170, 255), glow: (i == 4) ? 2.2 : 0, harmless: true, dim: 0.5});
			avo_orbit(ring, moon_x, moon_y, (i % 2 == 0) ? 1 : -1);

			for (var j = 0; j < count; j++) {
				ring[j].moon_part = (i + 1) / 5;
			}

			moon = array_concat(moon, ring);
		}
	};

	moon_place = function(x, y, radius) {
		moon_x = x;
		moon_y = y;
		moon_radius = radius;

		for (var i = 0; i < array_length(moon); i++) {
			with (moon[i]) {
				orbit_x = x;
				orbit_y = y;
				orbit_radius = radius * moon_part;
				orbit_steps = 0;
				image_xscale = 1.1 * radius / AVO_MOON_BIG + 0.15;
			}
		}
	};
	#endregion

	#region Down, then on 3 beats: up on the left, down on the right, and out of the floor in the middle
	timeline.during(avo_bar(47), avo_bar(51) - 0.03, function() {
		moon_begin();

		var bar = (time - avo_bar(0)) / (AVO_BEAT * 4);

		if (bar < 48) {
			var part = clamp((bar - 47.35) / 0.6, 0, 1);
			moon_place(AVO_INTRO_X, AVO_INTRO_Y + 560 * part * part, lerp(AVO_MOON_BIG, AVO_MOON_SMALL, part));

			//A short warning first
			for (var i = 0; i < array_length(moon); i++) {
				moon[i].harmless = (bar < 47.3);
			}
		} else if (bar < 48.25) {
			moon_place(AVO_MOON_LEFT, lerp(690, -165, (bar - 48) * 4), AVO_MOON_SMALL);
		} else if (bar < 48.5) {
			moon_place(800 - AVO_MOON_LEFT, lerp(-82, 770, (bar - 48.25) * 4), AVO_MOON_SMALL);
		} else {
			var part = 1 - sqr(1 - clamp((bar - 48.5) / 0.12, 0, 1));
			moon_place(AVO_INTRO_X, lerp(690, 610, part) + 8 * dsin(time * 400) * part, AVO_MOON_SMALL);
		}
	});

	//It moves on the beats tapped in the game (frames 4434, 4458 and 4481)
	timeline.beats(avo_bar(48), AVO_BEAT, 3, function() {
		moon_begin();
		avo_shake(9, 12);
	});

	//It's clear where it's going to be, every arrow is there until the circle comes: [bar, x, y, direction, steps]
	moon_arrows = [
		[47.25, AVO_MOON_LEFT, 540, 90, 69],
		[47.65, 800 - AVO_MOON_LEFT, 70, 270, 55],
		[48.05, AVO_INTRO_X, 550, 90, 41]
	];

	for (var i = 0; i < array_length(moon_arrows); i++) {
		timeline.at(avo_bar(moon_arrows[i][0]), function(index) {
			moon_begin();
			var arrow = moon_arrows[index];
			moon_arrow(arrow[1], arrow[2], arrow[3], arrow[4]);
		}, i);
	}

	moon_arrow = function(x, y, dir, steps) {
		avo_draw(AVO_DEPTH_FRONT, steps, function() {
			draw_set_alpha(0.5 + 0.5 * dsin(clock * 45));
			draw_set_color(#80D0FF);

			for (var i = 0; i < 3; i++) {
				var tip_x = arrow_x + lengthdir_x(26 * i, dir);
				var tip_y = arrow_y + lengthdir_y(26 * i, dir);
				draw_line_width(tip_x, tip_y, tip_x + lengthdir_x(36, dir + 140), tip_y + lengthdir_y(36, dir + 140), 6);
				draw_line_width(tip_x, tip_y, tip_x + lengthdir_x(36, dir - 140), tip_y + lengthdir_y(36, dir - 140), 6);
			}
		}, {arrow_x: x, arrow_y: y, dir: dir});
	};
	#endregion

	#region Small cherries that fall off it
	timeline.beats(avo_bar(47, 1), AVO_BEAT / 2, 14, function() {
		moon_begin();

		if (moon_y > -100 && moon_y < 700) {
			repeat (5) {
				var dir = random(360);
				avo_cherry(moon_x + lengthdir_x(moon_radius, dir), clamp(moon_y + lengthdir_y(moon_radius, dir), 40, 568), dir, random_range(1.5, 3), {scale: 0.6, color: c_white, fade: 8, grav: 0.02});
			}
		}

		avo_shake(4, 7);
	});
	#endregion

	#region Fountain
	timeline.every(avo_bar(48, 3), avo_bar(50, 3), 0.06, function(i) {
		moon_begin();
		avo_fountain(AVO_INTRO_X + random_range(-60, 60), 520, 2, 90 + 18 * dsin(i * 14), 44, 9, 15, 0.22, {scale: 0.8, color: make_color_hsv(150 + random(60), 180, 255)});

		if (i % 8 == 0) {
			avo_shake(4, 6);
		}
	});
	#endregion
}
#endregion

#region 1:34.2 - 1:37.9 Rows of very big cherries at the top and at the bottom
#macro AVO_GIANTS 7 //In each row

function avo_part_giants(timeline) {
	#region Setup
	giants = []; //First the top row, then the bottom one
	giants_ring = [];
	giants_kinds = [[ #50FF60, 0, 3], [ #50F0FF, 0.6, 3], [ #FF4050, 0.9, 5.5], [ #FFA030, 0, 5.5]]; //Color, curve and speed

	giants_begin = function() {
		if (!avo_scene(51, -1, "tunnel")) {
			return;
		}

		avo_flash(14);
		avo_vanish(objAvoCherry, 12);
		moon = [];

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		for (var i = 0; i < AVO_GIANTS * 2; i++) {
			giants[i] = avo_cherry(70 + 110 * (i % AVO_GIANTS), (i < AVO_GIANTS) ? 62 : 546, 0, 0, {scale: 3.6, color: #FF9030, fade: 10, glow: 1.6});
			giants[i].giant_y = giants[i].y;
		}
	};

	//One of the big ones shoots at the player, the color tells how it flies
	giants_shoot = function(index, count, spread) {
		if (index >= array_length(giants) || !instance_exists(giants[index])) {
			return;
		}

		var giant = giants[index];
		var kind = giants_kinds[irandom(3)];
		var curve = kind[1] * choose(-1, 1);

		for (var i = 0; i < count; i++) {
			var offset = (count > 1) ? (i / (count - 1) - 0.5) * spread : 0;
			avo_cherry(giant.x, giant.y, avo_aim_curved(giant.x, giant.y, curve, kind[2]) + offset, kind[2], {scale: 0.7, color: kind[0], curve: curve, life: 170, glow: 2});
		}

		giant.image_xscale = 4.2; //It jumps a bit when it shoots
	};

	//Splash when a big one gets smaller or disappears
	giants_splash = function(giant, count) {
		var up = (giant.y < AVO_INTRO_Y) ? 270 : 90;
		avo_fountain(giant.x, giant.y, count, up, 120, 3, 7, 0.1, {scale: 0.6, color: #FFD080});
	};
	#endregion

	timeline.during(avo_bar(51), avo_bar(53) - 0.03, function() {
		giants_begin();

		for (var i = 0; i < array_length(giants); i++) {
			with (giants[i]) {
				y = giant_y + 12 * dsin(other.time * 200 + i * 40);
				image_xscale += (3.6 - image_xscale) * 0.1;
			}
		}

		avo_orbit_move(giants_ring, AVO_INTRO_X, AVO_INTRO_Y);
	});

	#region A wave from the left to the right, then 4 groups splash
	timeline.beats(avo_bar(51), AVO_SLOT, 7, function(i) {
		giants_begin();
		giants_shoot(i, 1, 0);
		giants_shoot(i + AVO_GIANTS, 1, 0);
		avo_shake(3, 5);
	});

	timeline.beats(avo_bar(51, 2), AVO_BEAT / 2, 4, function(group) {
		giants_begin();

		for (var i = group; i < array_length(giants); i += 4) {
			if (instance_exists(giants[i])) {
				giants_splash(giants[i], 4);
				giants[i].image_xscale = 2;
			}
		}

		avo_shake(5, 7);
	});
	#endregion

	#region A circle closes the player in the middle, the big ones shoot and then disappear one by one
	timeline.at(avo_bar(52), function() {
		giants_begin();
		avo_flash(10);
		giants_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 60, 430, 0, 0, 0, {scale: 0.85, color: #FFC040, glow: 2, harmless: true, dim: 0.6});
		avo_orbit(giants_ring, AVO_INTRO_X, AVO_INTRO_Y, 1.5, 170, 24);

		//Whoever is too far away would be outside of it
		if (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, AVO_INTRO_X, AVO_INTRO_Y) > 130) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}
	});

	timeline.at(avo_bar(52, 1), function() {
		giants_begin();

		for (var i = 0; i < array_length(giants_ring); i++) {
			giants_ring[i].harmless = false;
		}
	});

	timeline.beats(avo_bar(52, 0.5), AVO_SLOT, 14, function(i) {
		giants_begin();

		//First the bottom row, then the top one
		var index = (i + AVO_GIANTS) % (AVO_GIANTS * 2);

		if (i % 2 == 0) {
			giants_shoot(index, 2, 30);
		}

		if (index < array_length(giants) && instance_exists(giants[index])) {
			giants_splash(giants[index], 5);
			avo_vanish(giants[index], 5);
		}

		avo_shake(4, 5);
	});

	timeline.at(avo_bar(52, 2), function() {
		giants_begin();
		avo_orbit_radius(giants_ring, 130, 40);
	});
	#endregion
}
#endregion

#region 1:37.9 - 1:52.7 The player is in a circle that moves with the keys, it gets smaller only on the last 3 beats while the screen gets white
#macro AVO_LOCK_COUNT 44
global.avo_lock_sizes = [175, 130, 92, 58]; //At first and then after every one of the last 3 beats

function avo_part_lock(timeline) {
	#region Setup
	lock_ring = [];
	lock_x = AVO_INTRO_X;
	lock_y = AVO_INTRO_Y;
	lock_dx = 0; //How far the middle is from the player
	lock_dy = 0;
	lock_radius = global.avo_lock_sizes[0];
	lock_goal = global.avo_lock_sizes[0];
	lock_white = 0;

	lock_begin = function() {
		if (!avo_scene(53, -1, "tunnel")) {
			return;
		}

		avo_flash(14);
		avo_vanish(objAvoCherry, 8);
		avo_zoom(1.25);
		avo_wobble(4, 2.8);

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		lock_x = AVO_INTRO_X;
		lock_y = AVO_INTRO_Y;

		//The same size at every start
		lock_goal = global.avo_lock_sizes[clamp(floor((time - avo_bar(59)) / (AVO_BEAT * 2)) + 1, 0, 3)];
		lock_radius = lock_goal + 120;
		lock_ring = avo_ring(lock_x, lock_y, AVO_LOCK_COUNT, lock_radius, 0, 0, 0, {scale: 0.9, color: #FF60C0, glow: 2, fade: 20});
		avo_orbit(lock_ring, lock_x, lock_y, 1);

		//White light over everything, it gets stronger with the last beats
		lock_white = 0;

		avo_draw(AVO_DEPTH_FRONT - 10, -1, function() {
			white = lerp(white, objAvoController.lock_white, 0.1);
			gpu_set_blendmode(bm_add);
			draw_set_alpha(white);
			draw_rectangle(-100, -100, room_width + 100, room_height + 100, false);
			gpu_set_blendmode(bm_normal);
		}, {white: 0});
	};
	#endregion

	#region The circle
	timeline.during(avo_bar(53), avo_bar(60, 2) - 0.03, function() {
		lock_begin();

		//It goes where the player goes but further: to the sides with the arrows, up with every jump, down when falling
		var side = (is_held(global.controls.right) ? 1 : 0) - (is_held(global.controls.left) ? 1 : 0);
		lock_dx = clamp(lock_dx + side * 0.9 - lock_dx * 0.012, -45, 45);
		lock_dy = clamp(lock_dy + sign(AVO_PLAYER.vspd) * 0.9 - lock_dy * 0.012, -45, 45);

		//The middle of the room pulls it back, otherwise it would end up in a corner
		lock_x = clamp(lerp(lock_x, AVO_PLAYER.x + lock_dx, 0.07), 32 + lock_radius * 0.85, 768 - lock_radius * 0.85);
		lock_y = clamp(lerp(lock_y, AVO_PLAYER.y + lock_dy, 0.07), 32 + lock_radius * 0.85, 576 - lock_radius * 0.85);

		lock_radius = lerp(lock_radius, lock_goal, 0.12);

		//All of its cherries grow on every beat
		var pulse = 1 - frac((time - AVO_FIRST_BEAT) / AVO_BEAT);

		for (var i = 0; i < array_length(lock_ring); i++) {
			with (lock_ring[i]) {
				orbit_x = other.lock_x;
				orbit_y = other.lock_y;
				orbit_radius = other.lock_radius;
				orbit_steps = 0;
				image_xscale = 0.75 + 0.45 * pulse * pulse;
				image_blend = make_color_hsv((other.time * 60 + i * 255 / AVO_LOCK_COUNT * 2) % 256, 170, 255);
			}
		}
	});
	#endregion

	#region Every cherry of the circle lets a small one go, most of them fly outwards
	timeline.beats(avo_bar(53, 2), AVO_BEAT * 2, 11, function(i) {
		lock_begin();

		for (var j = i % 2; j < array_length(lock_ring); j += 2) {
			//Every tenth of them has a break, always another one
			if ((j div 2 + i) % 10 == 9) {
				continue;
			}

			with (lock_ring[j]) {
				var inside = (j % 12 == i % 12);
				avo_cherry(x, y, orbit_angle + ((inside) ? 180 + random_range(-45, 45) : random_range(-70, 70)), random_range(1.8, 3), {scale: 0.55, color: c_white, glow: 2});
			}
		}

		avo_shake(6, 12);
	});

	//Something aimed in between, these bounce off the walls
	timeline.beats(avo_bar(54), AVO_BEAT * 2, 9, function() {
		lock_begin();

		if (array_length(lock_ring) > 0) {
			with (lock_ring[irandom(array_length(lock_ring) - 1)]) {
				avo_fan(x, y, 2, avo_aim(x, y), 24, 2.6, {scale: 0.65, color: #FFE040, glow: 2, bounces: -1, area: [32, 32, 768, 576], life: 260});
			}
		}
	});
	#endregion

	#region The camera comes closer 3 times and the circle gets smaller with it, then it dissolves in the white
	timeline.beats(avo_bar(59), AVO_BEAT * 2, 4, function(i) {
		lock_begin();
		lock_white = [0.15, 0.32, 0.5, 1][i];
		avo_zoom([1.5, 2, 2.7, 3.4][i]);
		avo_shake(8, 12);

		//Harmless light around the player
		avo_ring(AVO_PLAYER.x, AVO_PLAYER.y, 20, 10, random(18), 5, 0, {scale: 0.5, color: c_white, harmless: true, dim: 0.8, life: 25, glow: 3});

		if (i < 3) {
			lock_goal = global.avo_lock_sizes[i + 1];
			return;
		}

		avo_vanish(objAvoCherry, 20);

		for (var j = 0; j < array_length(lock_ring); j++) {
			with (lock_ring[j]) {
				orbiting = false;
				image_blend = c_white;
				direction = random(360);
				speed = random_range(1, 4);
				grow = 0.07;
				avo_vanish(id, 45);
			}
		}
	});
	#endregion
}
#endregion
