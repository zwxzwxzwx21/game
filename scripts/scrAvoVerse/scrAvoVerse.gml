///Attacks from 0:07 to 0:37, the list of them is at the top of scrAvoAttacks

//A bar has 16 slots, the fastest hits of the drums are that far from each other
#macro AVO_SLOT (AVO_BEAT / 4)

#region 0:07.4 - 0:09.3 Small shapes grow around the player, the camera is close
#macro AVO_LIFT_TOP 400
#macro AVO_SMALL_ZOOM 1.6

//The middles of the shapes are between these two rectangles around the platform (half of the width and height)
#macro AVO_SMALL_IN_X 90
#macro AVO_SMALL_IN_Y 74
#macro AVO_SMALL_OUT_X 130
#macro AVO_SMALL_OUT_Y 110
#macro AVO_SMALL_Y 366

function avo_part_small(timeline) {
	#region Setup
	small_lift = noone;
	small_x = 0; //Where the last shape was, the next one is somewhere else
	small_y = 0;
	small_shapes = array_shuffle([
		avo_points_circle(12),
		avo_points_circle(9),
		avo_points_polygon(3, 4),
		avo_points_polygon(3, 3),
		avo_points_polygon(4, 3),
		avo_points_polygon(5, 2),
		avo_points_star(5, 1),
		avo_points_heart(12)
	]);

	small_make_lift = function(y) {
		small_lift = instance_create_depth(256, y, layer_get_depth(AVO_BLOCK_LAYER) - 10, objMovingPlatform);
		small_lift.image_xscale = 288 / small_lift.sprite_width;
	};

	small_begin = function() {
		if (!avo_new_part(4)) {
			return;
		}

		if (!instance_exists(small_lift)) {
			small_make_lift(AVO_LIFT_TOP);
			avo_move_player(400, AVO_LIFT_TOP - 9);
		}

		avo_zoom(AVO_SMALL_ZOOM);
		avo_background("diamonds");
	};
	#endregion

	//After a death in the attack before this one the platform goes back down
	small_dead_y = undefined;

	small_dead = function() {
		if (instance_exists(small_lift)) {
			small_dead_y ??= small_lift.y;
			var part = min(dead_clock / 70, 1);
			small_lift.y = lerp(small_dead_y, room_height + 10, part * part * (3 - 2 * part));
		}
	};

	#region The platform comes from the bottom and picks the player up
	timeline.at(avo_bar(3, 2.5), function() {
		if (three_on && !dead) {
			small_make_lift(room_height);
		}
	});

	timeline.during(avo_bar(3, 2.5), avo_bar(4), function(progress) {
		if (!instance_exists(small_lift) || dead) {
			return;
		}

		small_lift.y = lerp(room_height, AVO_LIFT_TOP, progress);

		with (AVO_PLAYER) {
			var bottom = other.small_lift.y - 9;

			if (y > bottom) {
				y = bottom;
				yprevious = y;
				ysafe = y;
				vspd = min(vspd, 0);
				reset_jumps();
			}
		}
	});
	#endregion

	#region 8 shapes, 2 on every beat
	timeline.beats(avo_bar(4), AVO_BEAT / 2, 8, function(i) {
		small_begin();

		//Random place between the rectangles, but not right on the player
		var spot_x, spot_y;

		do {
			var out = random(1);
			spot_x = lerp(AVO_SMALL_IN_X, AVO_SMALL_OUT_X, out);
			spot_y = lerp(AVO_SMALL_IN_Y, AVO_SMALL_OUT_Y, out);

			if (choose(true, false)) {
				spot_x *= random_range(-1, 1);
				spot_y *= choose(-1, 1);
			} else {
				spot_x *= choose(-1, 1);
				spot_y *= random_range(-1, 1);
			}

			spot_x += AVO_INTRO_X;
			spot_y += AVO_SMALL_Y;
		} until (point_distance(spot_x, spot_y, AVO_PLAYER.x, AVO_PLAYER.y) > 60 && point_distance(spot_x, spot_y, small_x, small_y) > 70);

		small_x = spot_x;
		small_y = spot_y;
		avo_shape_burst(small_shapes[i], spot_x, spot_y, 4, random(360), 3.2, 24, {scale: 0.5, color: avo_rainbow(i)});
		avo_shake(3, 6);
	});
	#endregion
}
#endregion

#region 0:09.3 - 0:16.7 Shapes that bounce around
#macro AVO_VERSE_SPEED 4.5
#macro AVO_VERSE_START 5 //How many times faster the shapes are when they appear
#macro AVO_VERSE_KICK_SPEED 13 //Of the shapes that fly through the walls
#macro AVO_VERSE_LAST_SPEED 11 //Of the 6 shapes at the end
#macro AVO_VERSE_BOMB_SIZE 1.9 //Size of the black cherries
#macro AVO_VERSE_BOMB_COUNT 6 //Cherries in each circle that comes out of them
#macro AVO_VERSE_BOMB_WAVES 6 //Circles during one series of fast drums
#macro AVO_VERSE_BOMB_SPEED 10

function avo_part_verse(timeline) {
	#region Setup
	verse_big = [[], [], []]; //Bouncing cherries of the triangle, square and pentagon
	verse_x = AVO_INTRO_X; //Where the last shape was
	verse_y = 220;
	verse_colors = array_shuffle([0, 1, 2, 3, 4, 5, 6]); //Every shape has another color of the rainbow
	verse_bombs = []; //Pairs of black cherries: {cherries, angle, turn, clock, waves}

	//Two black cherries that grow, not next to the player
	verse_bomb_make = function() {
		var places = [];
		var cherries = [];

		while (array_length(places) < 2) {
			var bomb_x = random_range(120, 680);
			var bomb_y = random_range(110, 498);

			if (point_distance(bomb_x, bomb_y, AVO_PLAYER.x, AVO_PLAYER.y) > 230 && (array_length(places) == 0 || point_distance(bomb_x, bomb_y, places[0][0], places[0][1]) > 200)) {
				array_push(places, [bomb_x, bomb_y]);
			}
		}

		for (var i = 0; i < 2; i++) {
			cherries[i] = avo_cherry(places[i][0], places[i][1], 0, 0, {scale: 0, grow: AVO_VERSE_BOMB_SIZE / 22, fade: 22, color: c_black, outline: c_white, glow: 2, tint: #A060FF});
		}

		array_push(verse_bombs, {cherries: cherries, angle: random(360), turn: choose(-1, 1) * 14, clock: -1, waves: 0});
	};

	//They start to shrink and to shoot circles
	verse_bomb_fire = function() {
		for (var i = 0; i < array_length(verse_bombs); i++) {
			if (verse_bombs[i].clock == -1) {
				verse_bombs[i].clock = 0;

				for (var j = 0; j < 2; j++) {
					with (verse_bombs[i].cherries[j]) {
						image_xscale = AVO_VERSE_BOMB_SIZE * 1.25;
						grow = -image_xscale / 23;
						life = 22;
					}
				}
			}
		}
	};

	//Has to run in every step
	verse_bomb_step = function() {
		for (var i = array_length(verse_bombs) - 1; i >= 0; i--) {
			var bomb = verse_bombs[i];

			if (bomb.clock == -1) {
				continue;
			}

			while (bomb.waves < AVO_VERSE_BOMB_WAVES && bomb.clock >= bomb.waves * AVO_BEAT * AVO_FPS / AVO_VERSE_BOMB_WAVES) {
				for (var j = 0; j < 2; j++) {
					with (bomb.cherries[j]) {
						//Every circle is turned a bit more, so together they look like a spiral. The second cherry turns the other way
						avo_ring(x, y, AVO_VERSE_BOMB_COUNT, 6, bomb.angle + bomb.turn * bomb.waves * ((j == 0) ? 1 : -1), AVO_VERSE_BOMB_SPEED, 0, {scale: 0.5, color: c_black, outline: c_white, trail: 0});
					}
				}

				bomb.waves++;
			}

			if (++bomb.clock > 40) {
				array_delete(verse_bombs, i, 1);
			}
		}
	};

	//After a death: black cherries without an end, everything that bounces keeps its speed
	verse_dead = function(hit) {
		if (dead_clock == 1) {
			for (var i = 0; i < 3; i++) {
				avo_set_speed(verse_big[i], 1);
			}
		}

		if (hit && dead_count % 2 == 0) {
			verse_bomb_fire();
			verse_bomb_make();
		}

		verse_bomb_step();
	};

	//A place for a big shape that isn't next to the player
	verse_place = function() {
		do {
			verse_x = random_range(150, 650);
			verse_y = random_range(130, 478);
		} until (point_distance(verse_x, verse_y, AVO_PLAYER.x, AVO_PLAYER.y) > 190);
	};

	verse_begin = function() {
		if (!avo_new_part(5)) {
			return;
		}

		avo_zoom(1);
		avo_background("shapes");
		avo_vanish(objAvoCherry, 8);
		AVO_PLAYER.jump_total = -1; //Infinite jump

		with (objMovingPlatform) {
			image_alpha = 0.9; //It can't be stood on anymore
		}
	};
	#endregion

	#region The platform disappears
	timeline.during(avo_bar(5), avo_bar(5, 1), function(progress) {
		verse_begin();

		with (objMovingPlatform) {
			image_alpha = 0.9 * (1 - progress);

			if (progress > 0.9) {
				instance_destroy();
			}
		}
	});
	#endregion

	#region At the start of 3 bars: triangle, square, pentagon
	for (var bar = 0; bar < 3; bar++) {
		timeline.at(avo_bar(5 + bar), function(index) {
			verse_begin();

			//In the middle, or away from it when the player is there
			verse_x = AVO_INTRO_X;
			verse_y = 220;

			if (point_distance(verse_x, verse_y, AVO_PLAYER.x, AVO_PLAYER.y) < 190) {
				verse_x = (AVO_PLAYER.x < AVO_INTRO_X) ? 600 : 200;
			}

			var cherries = avo_shape_burst(avo_points_polygon(3 + index, 3), verse_x, verse_y, 45, random(360), AVO_VERSE_SPEED * AVO_VERSE_START, 0, {fade: 14, drag: 15, trail: 0});

			//Only the corners stay, the rest just shows the shape
			for (var i = 0; i < array_length(cherries); i++) {
				var cherry = cherries[i];
				cherry.image_blend = avo_rainbow(verse_colors[index]);
				cherry.full_speed /= AVO_VERSE_START;
				cherry.speed_min = cherry.full_speed;

				if (i % 3 == 0) {
					cherry.bounces = -1;
					cherry.area = [32, 32, 768, 576];

					//Easy to find between all the others: a white edge, a long trail, and always on top
					avo_cherry_set(cherry, {glow: 3, outline: c_white, trail: 3});
					cherry.depth -= 1;
					array_push(verse_big[index], cherry);
				}
			}

			avo_shake(6, 12);
		}, bar);
	}
	#endregion

	#region Two quick kicks in the middle of every bar: the same shape again, but it's very fast and flies through the walls
	for (var bar = 0; bar < 3; bar++) {
		for (var i = 0; i < 2; i++) {
			timeline.at(avo_bar(5 + bar) + (7 + 2 * i) * AVO_SLOT, function(index) {
				verse_begin();

				//In the same place as the last one when the player isn't there now
				if (point_distance(verse_x, verse_y, AVO_PLAYER.x, AVO_PLAYER.y) < 190) {
					verse_place();
				}

				avo_shape_burst(avo_points_polygon(3 + index, 3), verse_x, verse_y, 45, random(360), AVO_VERSE_KICK_SPEED, 0, {color: avo_rainbow(verse_colors[index]), fade: 5, trail: 0});
				avo_shake(2, 5);
			}, bar);
		}
	}
	#endregion

	#region Fast drums, two times in a bar and once more after them: two black cherries grow, then they shrink and shoot circles
	for (var i = 0; i < 7; i++) {
		var start = avo_bar(5, 1 + 2 * i);

		timeline.at(start - AVO_BEAT + 0.02, function() {
			verse_begin();
			verse_bomb_make();
		});

		timeline.at(start, function() {
			verse_begin();
			verse_bomb_fire();
		});
	}

	timeline.during(avo_bar(5), avo_bar(8, 2), function() {
		verse_begin();
		verse_bomb_step();
	});
	#endregion

	#region Everything that bounces slows down and stops
	timeline.during(avo_bar(7, 2.5), avo_bar(8, 1), function(progress) {
		verse_begin();

		for (var i = 0; i < 3; i++) {
			avo_set_speed(verse_big[i], 1 - progress);
		}
	});
	#endregion

	#region 7 hits: 6 new big shapes that bounce quickly, on the last one everything flies away from the player
	timeline.beats(avo_bar(8) + AVO_SLOT * 9, AVO_SLOT, 6, function(i) {
		verse_begin();
		verse_place();

		avo_shape_burst(avo_points_polygon(irandom_range(3, 5), 3), verse_x, verse_y, 45, random(360), AVO_VERSE_LAST_SPEED, 0, {color: avo_rainbow(verse_colors[i]), fade: 5, bounces: -1, area: [32, 32, 768, 576], glow: 2});
		avo_shake(3, 5);
	});

	timeline.at(avo_bar(8) + AVO_SLOT * 15, function() {
		verse_begin();

		var cherries = [];

		with (objAvoCherry) {
			array_push(cherries, id);
		}

		//The next attack removes them right after that, together with its flash
		avo_fly_away(cherries, 45);

		for (var i = 0; i < array_length(cherries); i++) {
			cherries[i].speed = 25;
			cherries[i].accel = 4;
		}

		avo_shake(6, 8);
	});
	#endregion
}
#endregion

#region 0:16.7 - 0:24.0 Two players in a circle with a line that goes around
#macro AVO_CAROUSEL_RADIUS 205
#macro AVO_CAROUSEL_TURN 0.9 //Degrees per step
#macro AVO_CAROUSEL_CURVE 1 //The same for the yellow cherries
#macro AVO_CAROUSEL_WHITE #F0F0FF

function avo_part_carousel(timeline) {
	#region Setup
	carousel_line = [];
	carousel_lights = []; //Every 6th cherry of the circle
	carousel_look = undefined;
	carousel_light = 0; //Goes up with every change of their color
	carousel_angle = 90;
	carousel_corner = irandom(3);
	carousel_bombs = [];

	//The circle with the line, also used by a version of attack 13 (scrAvoLab)
	//"look" has its colors: of the cherries, of the 3 that go along the line and of the lights
	carousel_make = function(turn, look) {
		carousel_look = look;

		//The middle is a part of the line
		var opts = {scale: 0.6, fade: 20, color: look.main, outline: look.moving};
		var circle = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 96, AVO_CAROUSEL_RADIUS, 0, 0, 0, opts);
		carousel_lights = array_filter(circle, function(cherry, index) {
			return (index % 6 == 0);
		});

		carousel_line = avo_line(AVO_INTRO_X, AVO_INTRO_Y - AVO_CAROUSEL_RADIUS + 12, AVO_INTRO_X, AVO_INTRO_Y + AVO_CAROUSEL_RADIUS - 12, 29, 0, 0, 0, opts);
		avo_orbit(circle, AVO_INTRO_X, AVO_INTRO_Y, 0);
		avo_orbit(carousel_line, AVO_INTRO_X, AVO_INTRO_Y, 0);
		avo_orbit_turn(circle, turn);
		avo_orbit_turn(carousel_line, turn);
	};

	carousel_begin = function() {
		if (!avo_new_part(9)) {
			return;
		}

		avo_zoom(1);
		avo_flash(18);
		instance_destroy(objAvoCherry);
		instance_destroy(objMovingPlatform);
		avo_background("carousel");
		avo_move_player(AVO_INTRO_X - 100, AVO_INTRO_Y);
		AVO_PLAYER.jump_total = -1;
		avo_twin(true);

		carousel_make(AVO_CAROUSEL_TURN, {main: AVO_CAROUSEL_WHITE, moving: c_black, lights: [ #30FF50, #4070FF, #FF3030, #FF60D0, #FFF030]});
	};

	//All lights get another color at once, the rest of the circle stays white
	carousel_blink = function() {
		carousel_light++;

		var color = carousel_look.lights[carousel_light % array_length(carousel_look.lights)];

		for (var i = 0; i < array_length(carousel_lights); i++) {
			with (carousel_lights[i]) {
				image_blend = color;
				image_xscale = 0.9;
				image_yscale = 0.9;
				glow = 5;
			}
		}

		with (objAvoBackground) {
			light = color;
		}
	};

	//3 cherries next to each other are black, they go along the line and back.
	//They are at one of its ends exactly when the lights change: 2 slow times and 4 fast ones in every bar
	carousel_sweep_line = function() {
		var last = array_length(carousel_line) - 3;
		var beat = ((time - AVO_FIRST_BEAT) / AVO_BEAT) % 4;
		var way = (beat < 2) ? beat : 2 + (beat - 2) * 2;
		var first = round(last * (1 - abs(way % 2 - 1)));

		for (var i = 0; i < array_length(carousel_line); i++) {
			with (carousel_line[i]) {
				var black = (i >= first && i < first + 3);
				image_blend = (black) ? other.carousel_look.moving : other.carousel_look.main;
				outline = (black) ? other.carousel_look.main : other.carousel_look.moving;
			}
		}
	};

	//The background turns with the line and the lights get darker again
	carousel_step = function() {
		if (instance_exists(carousel_line[0])) {
			carousel_angle = carousel_line[0].orbit_angle;
		}

		with (objAvoBackground) {
			angle = other.carousel_angle;
		}

		carousel_sweep_line();

		//The lights are the brightest right after they change
		for (var i = 0; i < array_length(carousel_lights); i++) {
			with (carousel_lights[i]) {
				glow = max(glow - 0.15, 3);
			}
		}
	};

	//Cherry from one of the corners to a random place in the circle
	carousel_shoot = function() {
		var corner_x = (carousel_corner % 2 == 0) ? 46 : 754;
		var corner_y = (carousel_corner < 2) ? 46 : 562;

		var goal_dir = random(360);
		var goal_len = random(AVO_CAROUSEL_RADIUS * 0.9);
		var goal_x = AVO_INTRO_X + lengthdir_x(goal_len, goal_dir);
		var goal_y = AVO_INTRO_Y + lengthdir_y(goal_len, goal_dir);
		avo_cherry(corner_x, corner_y, point_direction(corner_x, corner_y, goal_x, goal_y), random_range(3, 4), {scale: 0.75, color: c_orange, outline: c_black});

		carousel_corner = (carousel_corner + choose(1, 2, 3)) % 4;
	};

	//Yellow cherries next to the circle that explode later
	carousel_bomb = function(count) {
		var dir = random(360);

		for (var i = 0; i < count; i++) {
			var bomb_dir = dir + 360 / count * i + random_range(-25, 25);
			var bomb_x = AVO_INTRO_X + lengthdir_x(AVO_CAROUSEL_RADIUS + 34, bomb_dir);
			var bomb_y = AVO_INTRO_Y + lengthdir_y(AVO_CAROUSEL_RADIUS + 34, bomb_dir);
			array_push(carousel_bombs, avo_cherry(bomb_x, bomb_y, 0, 0, {scale: 0.6, grow: 0.02, fade: 40, glow: 2.5, color: c_yellow, outline: c_black}));
		}
	};
	#endregion

	timeline.at(avo_bar(9), function() {
		carousel_begin();
	});

	timeline.during(avo_bar(9), avo_bar(13) - 0.03, function() {
		carousel_begin();

		carousel_step();
	});

	#region Lights of the circle: two slow changes and four fast ones in every bar
	for (var bar = 9; bar < 13; bar++) {
		timeline.beats(avo_bar(bar), AVO_BEAT, 2, function() {
			carousel_begin();
			carousel_blink();
		});

		timeline.beats(avo_bar(bar, 2), AVO_BEAT / 2, 4, function() {
			carousel_begin();
			carousel_blink();
		});
	}
	#endregion

	#region Corners on every beat. The background changes its colors together with them
	timeline.beats(avo_bar(9), AVO_BEAT, 16, function(i) {
		carousel_begin();
		avo_background_color();

		if (i >= 1 && i < 15) {
			carousel_shoot();
			avo_shake(2, 5);
		}
	});
	#endregion

	#region Bombs: they appear and explode 2 beats later
	timeline.beats(avo_bar(9, 2), AVO_BEAT * 2, 7, function(i) {
		carousel_begin();

		for (var j = 0; j < array_length(carousel_bombs); j++) {
			with (carousel_bombs[j]) {
				avo_ring(x, y, 9, 4, random(40), 2.6, 0, {scale: 0.6, color: c_yellow, outline: c_black, curve: choose(-1, 1) * AVO_CAROUSEL_CURVE, life: 150});
				instance_destroy();
			}
		}

		carousel_bombs = [];

		if (i < 6) {
			carousel_bomb((i < 4) ? 1 : 2);
		}

		avo_shake(4, 8);
	});
	#endregion
}
#endregion

#region 0:24.0 - 0:29.6 Rectangle that gets smaller
//Half of the width and height of every size
#macro AVO_RECT_SIZES global.avo_rect_sizes
global.avo_rect_sizes = [[340, 240], [230, 160], [100, 66], [0, 0]];
#macro AVO_RECT_GAP 17 //Pixels between its cherries
#macro AVO_RECT_STEPS 12 //How long it takes to get smaller
#macro AVO_RECT_LEVELS global.avo_rect_levels
global.avo_rect_levels = [
	{zoom: 1.2, color: #FF4040, speed: 8, count: 6, near: 9},
	{zoom: 1.55, color: #FF9A20, speed: 6.5, count: 4.5, near: 7},
	{zoom: 2.2, color: #FFF040, speed: 5, count: 2, near: 0}
]; //For the first 3 sizes: the camera, color of everything, speed of the cherries, how many of them
   //appear every time and how many of them are already around the player at the start
#macro AVO_RECT_SPREAD 35 //Degrees, they don't fly exactly at the player

function avo_part_rect(timeline) {
	#region Setup
	rect_cherries = []; //"rect_pos" of each one is its place on the rectangle, from 0 to 1
	rect_w = 0;
	rect_h = 0;
	rect_w_goal = 0;
	rect_h_goal = 0;
	rect_steps = 0;
	rect_faked = false;
	rect_level = 0;
	rect_shots = []; //Cherries from behind the camera

	//Camera and background of a size
	rect_look = function(size) {
		rect_level = size;
		avo_zoom(AVO_RECT_LEVELS[size].zoom);

		with (objAvoBackground) {
			light = AVO_RECT_LEVELS[size].color;
		}
	};

	rect_begin = function() {
		if (!avo_new_part(13)) {
			return;
		}

		//Nothing of the circle is left when the flash goes away
		avo_twin(false);
		instance_destroy(objAvoCherry);
		instance_destroy(objAvoBackground);
		avo_flash(20);
		avo_background("corridor");
		avo_wobble(5, 4); //2 seconds from one side to the other
		AVO_PLAYER.jump_total = -1;

		//It's 0 unless the song was started later
		var size = clamp(floor((time - avo_bar(13)) / (AVO_BEAT * 4) + 0.001), 0, 2);

		rect_look(size);

		rect_w = AVO_RECT_SIZES[size][0];
		rect_h = AVO_RECT_SIZES[size][1];
		rect_w_goal = rect_w;
		rect_h_goal = rect_h;

		if (abs(AVO_PLAYER.x - AVO_INTRO_X) > rect_w - 30 || abs(AVO_PLAYER.y - AVO_INTRO_Y) > rect_h - 30) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		var count = rect_count(size);

		for (var i = 0; i < count; i++) {
			rect_cherries[i] = avo_cherry(AVO_INTRO_X, AVO_INTRO_Y, 0, 0, {color: AVO_RECT_LEVELS[size].color});
			rect_cherries[i].rect_pos = i / count;
			rect_cherries[i].rect_goal = i / count;
		}

		rect_place();

		if (size == 2) {
			rect_make_fake();
		}
	};

	//3 cherries in another shade in the middle of one of the sides, they are fake
	rect_make_fake = function() {
		var width = AVO_RECT_SIZES[2][0];
		var height = AVO_RECT_SIZES[2][1];
		var middles = [width / 2, width + height / 2, width * 1.5 + height, width * 2 + height * 1.5];
		var side = choose(1, 2, 3); //Right, bottom or left, never at the top
		var count = array_length(rect_cherries);
		var middle = round(middles[side] / (2 * (width + height)) * count);

		//On the left and right it's harder to get through because of the gravity
		for (var i = middle - 1; i <= middle + ((side % 2 == 1) ? 2 : 1); i++) {
			with (rect_cherries[(i + count) % count]) {
				harmless = true;
				image_blend = #808080;
			}
		}

		rect_faked = true;
	};

	//How many cherries a size needs
	rect_count = function(size) {
		return max(round(4 * (AVO_RECT_SIZES[size][0] + AVO_RECT_SIZES[size][1]) / AVO_RECT_GAP), 4);
	};

	//Puts every cherry on its place
	rect_place = function() {
		var width = rect_w * 2;
		var height = rect_h * 2;

		for (var i = 0; i < array_length(rect_cherries); i++) {
			with (rect_cherries[i]) {
				//Starts in the top left corner and goes around
				var dist = rect_pos * 2 * (width + height);

				if (dist < width) {
					x = dist;
					y = 0;
				} else if (dist < width + height) {
					x = width;
					y = dist - width;
				} else if (dist < width * 2 + height) {
					x = width * 2 + height - dist;
					y = height;
				} else {
					x = 0;
					y = 2 * (width + height) - dist;
				}

				x += AVO_INTRO_X - other.rect_w;
				y += AVO_INTRO_Y - other.rect_h;
			}
		}
	};

	//Starts moving to another size, cherries that don't fit anymore disappear
	rect_resize = function(size, steps) {
		rect_w_goal = AVO_RECT_SIZES[size][0];
		rect_h_goal = AVO_RECT_SIZES[size][1];
		rect_steps = steps;

		//Cherries of the last size leave. When it closes the player has to get out, so they also turn away then
		if (size == 3) {
			avo_fly_away(rect_shots);
			return;
		}

		for (var i = 0; i < array_length(rect_shots); i++) {
			with (rect_shots[i]) {
				speed *= 2;

				//The ones that would suddenly hit the player turn away, nobody could react to that
				if (abs(angle_difference(direction, avo_aim(x, y))) < 60) {
					direction = avo_aim(x, y) + 180;
				}
			}
		}

		rect_shots = [];
		rect_look(size);

		var count = rect_count(size);
		var old_count = array_length(rect_cherries);
		var left = [];

		for (var i = 0; i < old_count; i++) {
			var index = array_length(left);

			if (index < count && i >= floor(index * old_count / count)) {
				rect_cherries[i].rect_goal = index / count;
				rect_cherries[i].image_blend = AVO_RECT_LEVELS[size].color;
				array_push(left, rect_cherries[i]);
			} else {
				avo_vanish(rect_cherries[i], 10);
			}
		}

		rect_cherries = left;
	};

	//Cherries that appear right outside of the view and fly more or less to the player
	rect_shoot = function(index) {
		var level = AVO_RECT_LEVELS[rect_level];
		var camera = view_camera[0];
		var width = camera_get_view_width(camera) / 2;
		var height = camera_get_view_height(camera) / 2;
		var view_x = camera_get_view_x(camera) + width;
		var view_y = camera_get_view_y(camera) + height;

		//With 4.5 it's 4 and 5 in turns
		repeat (floor(level.count * (index + 1)) - floor(level.count * index)) {
			var dir = random(360);
			var dist = min(width / max(abs(dcos(dir)), 0.01), height / max(abs(dsin(dir)), 0.01)) + 40;
			var start_x = view_x + lengthdir_x(dist, dir);
			var start_y = view_y + lengthdir_y(dist, dir);
			array_push(rect_shots, avo_cherry(start_x, start_y, avo_aim(start_x, start_y) + random_range(-1, 1) * AVO_RECT_SPREAD, level.speed, {scale: 0.7, color: level.color, glow: 2, area: [-300, -300, 1100, 908]}));
		}
	};

	//Cherries that appear around the player, so there is something to avoid right away
	rect_surround = function() {
		var level = AVO_RECT_LEVELS[rect_level];
		var dir = random(360);

		for (var i = 0; i < level.near; i++) {
			var spot_dir = dir + 360 / level.near * (i + random_range(-0.3, 0.3));
			var dist = random_range(25, 33) * level.speed; //They get to the player after about half a second
			var start_x = AVO_PLAYER.x + lengthdir_x(dist, spot_dir);
			var start_y = AVO_PLAYER.y + lengthdir_y(dist, spot_dir);
			array_push(rect_shots, avo_cherry(start_x, start_y, spot_dir + 180 + random_range(-1, 1) * AVO_RECT_SPREAD, level.speed, {scale: 0.7, color: level.color, glow: 2, fade: 8, area: [-300, -300, 1100, 908]}));
		}
	};
	#endregion

	#region Sizes
	//Has to run in every step
	rect_update = function() {
		if (rect_steps > 0) {
			rect_w += (rect_w_goal - rect_w) / rect_steps;
			rect_h += (rect_h_goal - rect_h) / rect_steps;

			for (var i = 0; i < array_length(rect_cherries); i++) {
				with (rect_cherries[i]) {
					rect_pos += (rect_goal - rect_pos) / other.rect_steps;
				}
			}

			rect_steps--;
		}

		rect_place();
	};

	//After a death: it doesn't get smaller anymore, and when it was just closing it opens again
	rect_dead = function(hit) {
		if (dead_clock == 1 && rect_w_goal == 0) {
			rect_w_goal = AVO_RECT_SIZES[rect_level][0];
			rect_h_goal = AVO_RECT_SIZES[rect_level][1];
			rect_steps = 25;
		}

		rect_update();

		if (hit) {
			rect_shoot(dead_count);
		}
	};

	timeline.at(avo_bar(13), function() {
		rect_begin();
	});

	timeline.during(avo_bar(13), avo_bar(16) - 0.03, function() {
		rect_begin();
		rect_update();
	});

	timeline.at(avo_bar(14), function() {
		rect_begin();
		rect_resize(1, AVO_RECT_STEPS);
		avo_shake(5, 10);
	});

	//The third size and the fake cherries, they are the only way out before it closes
	timeline.at(avo_bar(15), function() {
		rect_begin();

		if (!rect_faked) {
			rect_resize(2, AVO_RECT_STEPS);
			rect_make_fake();
			avo_shake(5, 10);
		}
	});
	#endregion

	#region It closes
	timeline.at(avo_bar(15, 3), function() {
		rect_begin();
		rect_resize(3, 8);
		avo_shake(6, 20);
	});
	#endregion

	#region The first ones are already around the player. In the first size a moment later because of the flash
	for (var size = 0; size < 2; size++) {
		timeline.at(avo_bar(13 + size, (size == 0) ? 0.4 : 0.15), function() {
			rect_begin();
			rect_surround();
		});
	}
	#endregion

	#region Attacks from behind the camera, the yellow ones start together with the last size
	for (var size = 0; size < 3; size++) {
		timeline.beats(avo_bar(13 + size, (size == 2) ? 0.1 : 0.5), AVO_BEAT / 2, (size == 2) ? 5 : 7, function(i) {
			rect_begin();
			rect_shoot(i);
			avo_shake(2, 5);
		});
	}
	#endregion
}
#endregion

#region 0:29.6 - 0:31.4 Cherries make 1 2 3
#macro AVO_NUMBERS_COUNT 230 //Cherries that fly out of the middle
#macro AVO_NUMBERS_SAFE 36 //Half of the way without them, in pixels
#macro AVO_NUMBERS_W 68 //Size of a digit
#macro AVO_NUMBERS_H 114
#macro AVO_NUMBERS_GAP 11 //Pixels between its cherries
#macro AVO_NUMBERS_OUTLINE 14 //Pixels between the white middle and the black outline
#macro AVO_NUMBERS_SPACE 150 //Between the middles of digits

function avo_part_numbers(timeline) {
	#region Setup
	numbers_used = [];
	numbers_pool = []; //Grey cherries that flew out of the middle, only these make the digits

	//Lines of every digit as [x1, y1, x2, y2] from 0 to 1
	numbers_digits = [
		[[0.15, 0.22, 0.5, 0], [0.5, 0, 0.5, 1], [0.1, 1, 0.9, 1]],
		[[0, 0, 1, 0], [1, 0, 1, 0.5], [1, 0.5, 0, 0.5], [0, 0.5, 0, 1], [0, 1, 1, 1]],
		[[0, 0, 1, 0], [1, 0, 1, 1], [0, 1, 1, 1], [0.1, 0.5, 1, 0.5]]
	];

	numbers_begin = function() {
		if (!avo_new_part(16)) {
			return;
		}

		avo_zoom(1);
		avo_wobble(0);
		avo_background("dusk"); //Brighter than the others, otherwise the black outlines couldn't be seen
		AVO_PLAYER.jump_total = -1;

		//What's left of the rectangle flies apart with a lot more, quickly at first. They all kill,
		//but there is a narrow way without them in the direction of the player
		numbers_pool = array_filter(rect_cherries, function(cherry) {
			return instance_exists(cherry);
		});

		while (array_length(numbers_pool) < AVO_NUMBERS_COUNT) {
			array_push(numbers_pool, avo_cherry(AVO_INTRO_X, AVO_INTRO_Y, 0, 0));
		}

		var target = avo_target();
		var aim = avo_aim(AVO_INTRO_X, AVO_INTRO_Y);
		var gap = darcsin(min(AVO_NUMBERS_SAFE / max(point_distance(AVO_INTRO_X, AVO_INTRO_Y, target.x, target.y), 1), 1));

		for (var i = 0; i < AVO_NUMBERS_COUNT; i++) {
			with (numbers_pool[i]) {
				harmless = false;
				vanish = 0;
				image_blend = merge_color(#D8D8D8, #707070, random(1));
				image_xscale = random_range(0.6, 0.9);
				direction = aim + random_range(gap, 360 - gap);
				speed = random_range(6, 24);
				drag = 0.92;
				speed_min = 0.5;
			}
		}
	};

	//The outlines are ready from the start because finding their places takes a moment
	numbers_outlines = [];

	for (var i = 0; i < 3; i++) {
		numbers_outlines[i] = avo_places_outline(numbers_digits[i], AVO_INTRO_X + (i - 1) * AVO_NUMBERS_SPACE, 90 + AVO_NUMBERS_H / 2, AVO_NUMBERS_W, AVO_NUMBERS_H, AVO_NUMBERS_GAP, AVO_NUMBERS_OUTLINE);
	}

	//The closest grey cherries fly to their places in the digit: a white middle with a black outline
	numbers_make = function(index) {
		var outline = avo_gather(numbers_pool, numbers_outlines[index], c_black, 5);
		var middle = avo_write(numbers_pool, numbers_digits[index], AVO_INTRO_X + (index - 1) * AVO_NUMBERS_SPACE, 90 + AVO_NUMBERS_H / 2, AVO_NUMBERS_W, AVO_NUMBERS_H, AVO_NUMBERS_GAP, c_white, 5);

		for (var i = 0; i < array_length(middle); i++) {
			middle[i].depth -= 1;
		}

		numbers_used = array_concat(numbers_used, outline, middle);
	};

	//After a death: instead of the digits they make a :3 face, and the rainbow circle is its head
	numbers_dead = function() {
		if (dead_clock == 1) {
			colors_make(465, 60);

			for (var i = 0; i < 4; i++) {
				for (var j = 0; j < 24; j++) {
					avo_cherry_set(colors_inner[i][j], {color: c_white, glow: 0, scale: 1});
					avo_cherry_set(colors_outer[i][j], {color: c_black, glow: 0, scale: 1});
				}
			}
		}

		if (dead_clock == 20) {
			//Everything that flew out of the middle, also from the digits
			var pool = array_filter(array_concat(numbers_pool, numbers_used), function(cherry) {
				return (instance_exists(cherry) && cherry.vanish == 0);
			});

			while (array_length(pool) < 170) {
				var dir = random(360);
				array_push(pool, avo_cherry(AVO_INTRO_X + lengthdir_x(220, dir), AVO_INTRO_Y + lengthdir_y(220, dir), 0, 0, {fade: 10}));
			}

			//Two lines for the eyes and a mouth made of two arcs, above and below the GAME OVER text
			var face = [[305, 146, 305, 200], [495, 146, 495, 200]];

			for (var side = -1; side <= 1; side += 2) {
				for (var dir = 170; dir < 370; dir += 10) {
					array_push(face, [400 + side * 48 + lengthdir_x(48, dir), 420 + lengthdir_y(48, dir), 400 + side * 48 + lengthdir_x(48, dir + 10), 420 + lengthdir_y(48, dir + 10)]);
				}
			}

			avo_gather(pool, avo_places_outline(face, 0.5, 0.5, 1, 1, AVO_NUMBERS_GAP, AVO_NUMBERS_OUTLINE - 2), c_black, 16);
			var middle = avo_write(pool, face, 0.5, 0.5, 1, 1, AVO_NUMBERS_GAP, c_white, 16);

			for (var i = 0; i < array_length(middle); i++) {
				middle[i].depth -= 1;
			}

			avo_vanish(pool, 25);
		}
	};
	#endregion

	timeline.at(avo_bar(16), function() {
		numbers_begin();
		avo_shake(6, 10);
	});

	//Random ones around the digits that just fly around
	timeline.every(avo_bar(16), avo_bar(16, 3), 0.06, function() {
		numbers_begin();

		var start_x = random_range(140, 660);
		var start_y = random_range(50, 250);

		if (point_distance(start_x, start_y, AVO_PLAYER.x, AVO_PLAYER.y) > 110) {
			avo_cherry(start_x, start_y, random(360), random_range(1, 2.5), {scale: 0.7, fade: 12, color: avo_rainbow(irandom(6))});
		}
	});

	//They are ready on frames 1520, 1531 and 1543
	timeline.beats(avo_bar(16, 1.5), AVO_BEAT / 2, 3, function(i) {
		numbers_begin();
		numbers_make(i);
		avo_shake(7, 10);
	});

	timeline.at(avo_bar(16, 3.25), function() {
		numbers_begin();
		avo_fly_away(numbers_used, 16);
		avo_vanish(numbers_pool, 12);
	});
}
#endregion

#region 0:31.4 - 0:33.3 Rainbow circle, its parts attack one after another
#macro AVO_COLORS_RADIUS 235
#macro AVO_COLORS_REPEAT 3 //How many times the whole rainbow fits in the circle
#macro AVO_COLORS_FLOW 4 //How many colors every place goes through in a second

function avo_part_colors(timeline) {
	#region Setup
	//12 parts with 8 cherries each, they are in 4 groups that attack one after another. The outer circle flies
	//through the middle, so the inner one still has no holes. What they look like has nothing to do with the groups
	colors_inner = [[], [], [], []];
	colors_outer = [[], [], [], []];
	colors_angle = random(360);
	colors_ready = false;

	colors_make = function(radius, steps) {
		if (colors_ready) {
			return;
		}

		colors_ready = true;

		for (var i = 0; i < 2; i++) {
			var ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 96, radius + 24 * i, colors_angle, 0, 0, {fade: 12});
			avo_orbit(ring, AVO_INTRO_X, AVO_INTRO_Y, 0, AVO_COLORS_RADIUS + 24 * i, steps);

			for (var j = 0; j < 96; j++) {
				var group = (j div 8) % 4;
				ring[j].colors_place = j / 96 * 7 * AVO_COLORS_REPEAT;
				array_push((i == 0) ? colors_inner[group] : colors_outer[group], ring[j]);
			}
		}
	};

	colors_begin = function() {
		if (avo_new_part(17)) {
			avo_zoom(1);
			AVO_PLAYER.jump_total = -1;

			if (!colors_ready) {
				avo_move_player(AVO_INTRO_X, AVO_INTRO_Y + 100);
			}

			colors_make(AVO_COLORS_RADIUS, 1);
		}
	};

	//Two neighboring groups of the inner circle stop in the middle. The edges of the pair disappear,
	//so there is a narrow safe place between both pairs
	colors_gather = function(group) {
		for (var i = 0; i < array_length(colors_inner[group]); i++) {
			var place = (i % 8) + 8 * (group % 2); //From 0 to 15 in its pair

			if (place < 3 || place > 12) {
				avo_vanish(colors_inner[group][i], 6);
				continue;
			}

			var dir = random(360);
			var len = random(22);
			colors_inner[group][i].image_xscale = 0.9;
			colors_inner[group][i].image_yscale = 0.9;
			avo_fly_to(colors_inner[group][i], AVO_INTRO_X + lengthdir_x(len, dir), AVO_INTRO_Y + lengthdir_y(len, dir), 17);
		}
	};

	//After a death: pieces of a rainbow circle without an end, the circle itself goes away
	colors_dead = function(hit) {
		if (dead_clock == 1) {
			with (objAvoCherry) {
				if (orbiting) {
					avo_vanish(id, 40);
				}
			}
		}

		if (hit) {
			var start = random(120);
			var place = random(7);

			for (var i = 0; i < 24; i++) {
				//3 pieces, first they only shine
				var dir = start + 120 * (i div 8) + 3.7 * (i % 8);
				var cherry = avo_cherry(AVO_INTRO_X + lengthdir_x(285, dir), AVO_INTRO_Y + lengthdir_y(285, dir), dir + 180, 7, {fade: 10, delay: 12, glow: 2.4});
				cherry.colors_place = place + i / 96 * 7 * AVO_COLORS_REPEAT;
			}

			avo_shake(4, 8);
		}

		with (objAvoCherry) {
			if (colors_place != undefined) {
				image_blend = avo_rainbow_smooth(colors_place + other.dead_clock / AVO_FPS * AVO_COLORS_FLOW);
			}
		}
	};

	//Cherries that are going to move on the next hit light up
	colors_warn = function(cherries) {
		for (var i = 0; i < array_length(cherries); i++) {
			with (cherries[i]) {
				glow = 2.4;
				image_xscale = 1.2;
				image_yscale = 1.2;
			}
		}
	};
	#endregion

	//It closes in from the corners of the room during the numbers
	timeline.at(avo_bar(16, 0.75), function() {
		numbers_begin();
		colors_make(465, 72);
	});

	//The rainbow flows around the circle all the time, also when its parts are already flying
	timeline.during(avo_bar(16, 0.75), avo_bar(17) + AVO_SLOT * 13 - 0.02, function() {
		for (var i = 0; i < 4; i++) {
			for (var j = 0; j < 24; j++) {
				if (j < array_length(colors_inner[i])) {
					with (colors_inner[i][j]) {
						image_blend = avo_rainbow_smooth(colors_place + other.time * AVO_COLORS_FLOW);
					}

					with (colors_outer[i][j]) {
						image_blend = avo_rainbow_smooth(colors_place + other.time * AVO_COLORS_FLOW);
					}
				}
			}
		}
	});

	//Each one is shown one hit earlier, the first one much earlier
	timeline.at(avo_bar(16, 3.5) - 0.6, function() {
		colors_warn(colors_outer[0]);
	});

	timeline.beats(avo_bar(16, 3.5), AVO_BEAT / 2, 6, function(i) {
		if (i < 4) {
			colors_warn(colors_outer[i]);
		} else {
			colors_warn(colors_inner[(i - 4) * 2]);
			colors_warn(colors_inner[(i - 4) * 2 + 1]);
		}
	});

	timeline.beats(avo_bar(17), AVO_BEAT / 2, 4, function(i) {
		colors_begin();

		for (var j = 0; j < array_length(colors_outer[i]); j++) {
			//Without the edges it's possible to squeeze in between two groups
			if (j % 8 == 0 || j % 8 == 7) {
				avo_vanish(colors_outer[i][j], 6);
				continue;
			}

			with (colors_outer[i][j]) {
				orbiting = false;
				direction = point_direction(x, y, AVO_INTRO_X, AVO_INTRO_Y);
				speed = 7;
				image_xscale = 0.9;
				image_yscale = 0.9;
			}
		}

		avo_shake(4, 8);
	});

	//2 groups at once
	timeline.beats(avo_bar(17, 2), AVO_BEAT / 2, 2, function(i) {
		colors_begin();
		colors_gather(i * 2);
		colors_gather(i * 2 + 1);
		avo_shake(5, 8);
	});

	//They fly out as a propeller. Its blades go where the second pair came from
	timeline.at(avo_bar(17) + AVO_SLOT * 13, function() {
		colors_begin();

		var blades = array_concat(colors_inner[0], colors_inner[1], colors_inner[2], colors_inner[3]);

		for (var i = 0; i < array_length(blades); i++) {
			with (blades[i]) {
				var row = i div 3;
				glow = 0;
				var middle = other.colors_angle + 120 * (i % 3) + 30 * 2 + 28;
				var curve_side = (row % 2 == 0) ? 1 : -1;
				move_steps = 0;
				orbiting = false;
				direction = middle + curve_side * (18 - row * 1.4);
				speed = 4 + row * 0.25;
				image_blend = avo_rainbow(row div 5);
			}
		}

		avo_shake(9, 15);
	});
}
#endregion

#region 0:33.3 - 0:35.1 Two colored circles, the player has to get from the side into the black and white circle in the middle
#macro AVO_MONO_RADIUS 90
#macro AVO_MONO_RUN_SPEED 4 //The player is faster, with the normal 3 there isn't enough time
#macro AVO_RAINBOW_FASTER 1.3 //The same as before this attack had two circles, but faster

function avo_part_rainbow(timeline) {
	#region Setup
	mono_ring = []; //The circle in the middle, the black and white part uses the same one
	mono_drift = 0; //Speed of the background, it goes the other way than the player looks
	rainbow_sources = []; //The two circles, only the half that is inside of the room

	//Things that are the same in this part and in the next one. One half of the circle is white and the other one black
	mono_prepare = function(x, y) {
		avo_zoom(1);
		instance_destroy(objAvoCherry);
		avo_background("checker");
		avo_move_player(x, y);
		avo_mono(1);
		AVO_PLAYER.jump_total = -1;
		AVO_PLAYER.run_speed = AVO_MONO_RUN_SPEED;
		mono_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 30, AVO_MONO_RADIUS, random(360), 0, 0, {scale: 0.8});

		for (var i = 0; i < 30; i++) {
			avo_cherry_set(mono_ring[i], {side: (i < 15) ? 1 : 0});
		}

		avo_orbit(mono_ring, AVO_INTRO_X, AVO_INTRO_Y, choose(-0.7, 0.7));
	};

	rainbow_begin = function() {
		if (!avo_new_part(18)) {
			return;
		}

		avo_flash(16);
		mono_prepare(choose(154, 646), AVO_INTRO_Y);

		for (var i = 0; i < 2; i++) {
			for (var j = 0; j <= 15; j++) {
				var dir = 12 * j + ((i == 0) ? 180 : 0);
				array_push(rainbow_sources, avo_cherry(AVO_INTRO_X + lengthdir_x(AVO_MONO_RADIUS, dir), rainbow_y(i) + lengthdir_y(AVO_MONO_RADIUS, dir), 0, 0, {scale: 0.8, glow: 2}));
			}
		}
	};

	rainbow_y = function(index) {
		return (index == 0) ? 32 : 576;
	};
	#endregion

	#region Colors get lighter close to the middle, also of the player and of the background
	timeline.during(avo_bar(18), avo_bar(20) - 0.03, function() {
		if (time < avo_bar(19)) {
			rainbow_begin();

			var far = point_distance(AVO_PLAYER.x, AVO_PLAYER.y, AVO_INTRO_X, AVO_INTRO_Y);
			mono_alpha = clamp((320 - far) / 190, 0, 1);

			with (objAvoCherry) {
				if (pastel != undefined) {
					image_blend = merge_color(pastel, c_white, 0.8 * clamp(1 - point_distance(x, y, AVO_INTRO_X, AVO_INTRO_Y) / 280, 0, 1));
				}
			}

			with (objAvoBackground) {
				rainbow = (other.dead) ? rainbow : 1 - (other.time - avo_bar(18)) / (AVO_BEAT * 4);
			}
		} else {
			mono_begin();
		}

		//The background follows where the player looks
		mono_drift = approach(mono_drift, -1.4 * AVO_PLAYER.xscale, 0.04);

		with (objAvoBackground) {
			offset += other.mono_drift;
		}
	});
	#endregion

	#region 8 hits from both circles in turns, the last two are shapes
	timeline.beats(avo_bar(18), AVO_BEAT / 2, 8, function(i) {
		rainbow_begin();

		var source = i % 2;
		var color = avo_rainbow(i);
		var cherries = [];

		//The one that shoots shines
		for (var j = 0; j < array_length(rainbow_sources); j++) {
			var active = (j div 16 == source);
			rainbow_sources[j].pastel = (active) ? color : avo_rainbow(i - 1 + 7);
			rainbow_sources[j].glow = (active) ? 3.5 : 1.2;
		}

		if (i < 6) {
			for (var j = 0; j < 12; j++) {
				var dir = 15 * j + random(15) + ((source == 0) ? 180 : 0);
				array_push(cherries, avo_cherry(AVO_INTRO_X + lengthdir_x(AVO_MONO_RADIUS, dir), rainbow_y(source) + lengthdir_y(AVO_MONO_RADIUS, dir), dir, random_range(3, 8) * AVO_RAINBOW_FASTER, {scale: 0.7}));
			}
		} else {
			cherries = avo_shape_burst((i == 6) ? avo_points_star(5, 4) : avo_points_heart(40), AVO_INTRO_X, rainbow_y(source), AVO_MONO_RADIUS * 1.6, (source == 0) ? 180 : 0, 6 * AVO_RAINBOW_FASTER, 0, {scale: 0.7});
		}

		for (var j = 0; j < array_length(cherries); j++) {
			cherries[j].pastel = color;
		}

		avo_shake(4, 7);
	});
	#endregion
}
#endregion

#region 0:35.1 - 0:37.0 Black and white circles close in on the player while a bar turns, only the right color helps
#macro AVO_WAVE_COUNT 48 //Cherries in each of them
#macro AVO_WAVE_SPEED 15
#macro AVO_WAVE_STEPS 30 //How long it takes to get to the middle
#macro AVO_BAR_TURN 3.9 //Degrees per step, half of a turn takes 2 beats

function avo_part_mono(timeline) {
	#region Setup
	mono_begin = function() {
		if (!avo_new_part(19)) {
			return;
		}

		//Started right here, without the part before
		if (array_length(mono_ring) == 0) {
			mono_prepare(AVO_INTRO_X, AVO_INTRO_Y);
		}

		avo_flash(10);
		mono_alpha = 1;

		with (objAvoBackground) {
			rainbow = 0;
			boxes = 1;
		}

		//Now black and white cherries are in turns and there are more of them, so nobody can get out or in
		var angle = random(360);
		var turn = choose(-1, 1);

		with (mono_ring[0]) {
			angle = orbit_angle;
			turn = sign(orbit_turn);
		}

		for (var i = 0; i < array_length(mono_ring); i++) {
			instance_destroy(mono_ring[i]);
		}

		avo_vanish(objAvoCherry, 8);
		mono_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 60, AVO_MONO_RADIUS, angle, 0, 0, {scale: 0.8});

		for (var i = 0; i < 60; i++) {
			avo_cherry_set(mono_ring[i], {side: i % 2});
		}

		avo_orbit(mono_ring, AVO_INTRO_X, AVO_INTRO_Y, 0.7 * turn);

		//A bar through the middle, one half is white and the other one black. It turns quickly against the circle
		var bar_angle = random(360);

		for (var half = 0; half < 2; half++) {
			var bar = [];

			for (var i = 0; i < 6; i++) {
				var dir = bar_angle + 180 * half;
				bar[i] = avo_cherry(AVO_INTRO_X + lengthdir_x(14 + 12 * i, dir), AVO_INTRO_Y + lengthdir_y(14 + 12 * i, dir), 0, 0, {scale: 0.6, fade: 18, side: half});
			}

			avo_orbit(bar, AVO_INTRO_X, AVO_INTRO_Y, -AVO_BAR_TURN * turn);
		}
	};

	//A whole circle that gets to the middle after the given steps. "kind" is 0 for black, 1 for white and 2 for both:
	//then one half is black and the other one white
	mono_wave = function(kind, steps, radius = 0) {
		var cherries = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, AVO_WAVE_COUNT, radius + AVO_WAVE_SPEED * steps, random(360), 0, 0, {scale: 0.8, fade: 5});

		for (var i = 0; i < AVO_WAVE_COUNT; i++) {
			avo_cherry_set(cherries[i], {side: (kind == 2) ? i div (AVO_WAVE_COUNT / 2) : kind});

			if (radius == 0) {
				cherries[i].life = steps;
			}
		}

		avo_orbit(cherries, AVO_INTRO_X, AVO_INTRO_Y, 0, radius, steps);
	};

	//After a death: they come without an end
	mono_dead = function(hit) {
		if (hit) {
			mono_wave(irandom(2), AVO_WAVE_STEPS);
			avo_shake(3, 6);
		}
	};
	#endregion

	timeline.at(avo_bar(19), function() {
		mono_begin();
	});

	#region They are in the middle on every hit from the second beat: 2 white ones, 2 black ones and 3 with both colors
	for (var i = 0; i < 7; i++) {
		//The first one has less time, so it starts closer
		var steps = (i == 0) ? 22 : AVO_WAVE_STEPS;

		timeline.at(avo_bar(19, 1 + i / 2) - steps / AVO_FPS, function(wave) {
			mono_begin();

			if (wave < 6) {
				mono_wave((wave < 4) ? 1 - wave div 2 : 2, (wave == 0) ? 22 : AVO_WAVE_STEPS);
			} else {
				//The last one stays around the player, that's the circle of the next attack
				mono_wave(2, AVO_WAVE_STEPS, AVO_MONO_RADIUS);
			}
		}, i);
	}

	timeline.beats(avo_bar(19, 1), AVO_BEAT / 2, 6, function() {
		mono_begin();
		avo_shake(4, 7);
	});
	#endregion
}
#endregion
