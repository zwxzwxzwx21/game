///Attacks from 0:07 to 0:37, the list of them is at the top of scrAvoAttacks

//A bar has 16 slots, the fastest hits of the drums are that far from each other
#macro AVO_SLOT (AVO_BEAT / 4)

#region 0:07.4 - 0:09.3 Small shapes from the sides, the camera is close
#macro AVO_LIFT_TOP 400
#macro AVO_SMALL_ZOOM 1.6

function avo_part_small(timeline) {
	#region Setup
	small_lift = noone;
	small_shapes = array_shuffle([
		avo_points_circle(9),
		avo_points_polygon(3, 3),
		avo_points_polygon(4, 2),
		avo_points_polygon(5, 2),
		avo_points_star(5, 1),
		avo_points_heart(10)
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
	};
	#endregion

	#region The platform comes from the bottom and picks the player up
	timeline.at(avo_bar(3, 2.5), function() {
		if (three_on) {
			small_make_lift(room_height);
		}
	});

	timeline.during(avo_bar(3, 2.5), avo_bar(4), function(progress) {
		if (!instance_exists(small_lift)) {
			return;
		}

		small_lift.y = lerp(room_height, AVO_LIFT_TOP, progress);

		with (objPlayer) {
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

	#region Shapes: 1-2, 1-2, 1-2
	timeline.at(avo_bar(4) + 0.01, function() {
		small_begin();
	});

	timeline.beats(avo_bar(4, 0.5), AVO_BEAT / 2, 6, function(i) {
		small_begin();

		//One from the left, one from the right
		var start_x = cam_x + ((i % 2 == 0) ? -235 : 235);
		var start_y = clamp(objPlayer.y - random_range(-5, 60), 250, AVO_LIFT_TOP - 20);
		var color = avo_rainbow(i);

		avo_shape(small_shapes[i], start_x, start_y, 24, random(360), avo_aim(start_x, start_y), 3.2, {scale: 0.45, fade: 8, color: color});
		avo_shake(3, 6);
	});
	#endregion
}
#endregion

#region 0:09.3 - 0:16.7 Bursts from the sides and shapes that bounce around
#macro AVO_VERSE_SPEED 4.5

function avo_part_verse(timeline) {
	#region Setup
	verse_big = [[], [], []]; //Bouncing cherries of the triangle, square and pentagon
	verse_small = [[], [], []]; //The ones that came out of them
	verse_colors = [c_red, #4878FF, c_lime];
	verse_from = [0, 0];

	verse_begin = function() {
		if (!avo_new_part(5)) {
			return;
		}

		avo_zoom(1);
		avo_vanish(objAvoCherry, 8);
		objPlayer.jump_total = -1; //Infinite jump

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
			var shape_x = AVO_INTRO_X;
			var shape_y = 220;

			if (point_distance(shape_x, shape_y, objPlayer.x, objPlayer.y) < 190) {
				shape_x = (objPlayer.x < AVO_INTRO_X) ? 600 : 200;
			}

			var cherries = avo_shape_burst(avo_points_polygon(3 + index, 3), shape_x, shape_y, 45, random(360), AVO_VERSE_SPEED, 0, {fade: 14, color: verse_colors[index]});

			//Only the corners stay, the rest just shows the shape
			for (var i = 0; i < array_length(cherries); i++) {
				if (i % 3 == 0) {
					with (cherries[i]) {
						bounces = -1;
						area = [32, 32, 768, 576];
						image_xscale = 1.25;
						image_yscale = 1.25;
						glow = 2;
					}

					array_push(verse_big[index], cherries[i]);
				} else {
					cherries[i].image_xscale = 0.7;
					cherries[i].image_yscale = 0.7;
				}
			}

			avo_shake(6, 12);
		}, bar);
	}
	#endregion

	#region Bursts on the drums
	var hits = [[4, 7, 9, 12], [2, 3, 4, 7, 9, 11, 12], [2, 3, 4, 7, 9, 11, 12]];

	for (var bar = 0; bar < 3; bar++) {
		for (var i = 0; i < array_length(hits[bar]); i++) {
			var slot = hits[bar][i];
			var repeated = (i > 0 && hits[bar][i - 1] == slot - 1); //Quick hits come from the same place

			timeline.at(avo_bar(5 + bar) + slot * AVO_SLOT, function(again) {
				verse_begin();

				if (!again) {
					//Corners and the middles of the sides, but not next to the player
					var places = [[46, 46], [754, 46], [46, 562], [754, 562], [46, 304], [754, 304], [400, 46]];

					do {
						verse_from = places[irandom(array_length(places) - 1)];
					} until (point_distance(verse_from[0], verse_from[1], objPlayer.x, objPlayer.y) > 240);
				}

				avo_fan(verse_from[0], verse_from[1], 5, avo_aim(verse_from[0], verse_from[1]) + random_range(-6, 6), 70, 5, {scale: 0.7, color: #FFE8A0});
				avo_shake(2, 5);
			}, repeated);
		}
	}
	#endregion

	#region They slow down and make circles on 3 double hits
	timeline.during(avo_bar(7, 2.5), avo_bar(8), function(progress) {
		verse_begin();

		for (var i = 0; i < 3; i++) {
			avo_set_speed(verse_big[i], 1 - progress);
		}
	});

	timeline.beats(avo_bar(8), AVO_SLOT * 3, 3, function() {
		verse_begin();

		for (var i = 0; i < 3; i++) {
			avo_set_speed(verse_big[i], 0);

			for (var j = 0; j < array_length(verse_big[i]); j++) {
				var big = verse_big[i][j];

				if (!instance_exists(big)) {
					continue;
				}

				var small = avo_ring(big.x, big.y, 8, 8, random(45), 1.5, 0, {scale: 0.45, color: verse_colors[i]});
				verse_small[i] = array_concat(verse_small[i], small);
			}
		}

		avo_shake(5, 8);
	});
	#endregion

	#region 7 hits: each one sends a group away from the player, the last one destroys the rest
	timeline.beats(avo_bar(8) + AVO_SLOT * 9, AVO_SLOT, 7, function(i) {
		verse_begin();

		if (i < 3) {
			avo_fly_away(verse_small[i]);
		} else if (i < 6) {
			avo_fly_away(verse_big[i - 3]);
		} else {
			avo_evaporate();
		}

		avo_shake(4, 6);
	});
	#endregion
}
#endregion

#region 0:16.7 - 0:24.0 Two players in a circle with a line that goes around
#macro AVO_CAROUSEL_RADIUS 205
#macro AVO_CAROUSEL_TURN 0.9 //Degrees per step

function avo_part_carousel(timeline) {
	#region Setup
	carousel_line = [];
	carousel_angle = 90;
	carousel_corner = irandom(3);
	carousel_bombs = [];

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
		objPlayer.jump_total = -1;
		avo_twin(true);

		//The middle is a part of the line
		var opts = {scale: 0.6, fade: 20, color: #F0F0FF};
		var circle = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 96, AVO_CAROUSEL_RADIUS, 0, 0, 0, opts);
		carousel_line = avo_line(AVO_INTRO_X, AVO_INTRO_Y - AVO_CAROUSEL_RADIUS + 12, AVO_INTRO_X, AVO_INTRO_Y + AVO_CAROUSEL_RADIUS - 12, 29, 0, 0, 0, opts);
		avo_orbit(circle, AVO_INTRO_X, AVO_INTRO_Y, 0);
		avo_orbit(carousel_line, AVO_INTRO_X, AVO_INTRO_Y, 0);
		avo_orbit_turn(circle, AVO_CAROUSEL_TURN);
		avo_orbit_turn(carousel_line, AVO_CAROUSEL_TURN);
	};

	//"count" cherries from one of the corners to random places in the circle
	carousel_shoot = function(count) {
		var corner_x = (carousel_corner % 2 == 0) ? 46 : 754;
		var corner_y = (carousel_corner < 2) ? 46 : 562;

		repeat (count) {
			var goal_dir = random(360);
			var goal_len = random(AVO_CAROUSEL_RADIUS * 0.9);
			var goal_x = AVO_INTRO_X + lengthdir_x(goal_len, goal_dir);
			var goal_y = AVO_INTRO_Y + lengthdir_y(goal_len, goal_dir);
			avo_cherry(corner_x, corner_y, point_direction(corner_x, corner_y, goal_x, goal_y), random_range(3, 4), {scale: 0.75, color: c_orange});
		}

		carousel_corner = (carousel_corner + choose(1, 2, 3)) % 4;
	};

	//Yellow cherries next to the circle that explode later
	carousel_bomb = function(count) {
		var dir = random(360);

		for (var i = 0; i < count; i++) {
			var bomb_dir = dir + 360 / count * i + random_range(-25, 25);
			var bomb_x = AVO_INTRO_X + lengthdir_x(AVO_CAROUSEL_RADIUS + 34, bomb_dir);
			var bomb_y = AVO_INTRO_Y + lengthdir_y(AVO_CAROUSEL_RADIUS + 34, bomb_dir);
			array_push(carousel_bombs, avo_cherry(bomb_x, bomb_y, 0, 0, {scale: 0.6, grow: 0.02, fade: 40, glow: 2.5, color: c_yellow}));
		}
	};
	#endregion

	timeline.at(avo_bar(9), function() {
		carousel_begin();
	});

	timeline.during(avo_bar(9), avo_bar(13) - 0.03, function() {
		carousel_begin();

		if (instance_exists(carousel_line[0])) {
			carousel_angle = carousel_line[0].orbit_angle;
		}

		with (objAvoBackground) {
			angle = other.carousel_angle;
		}
	});

	#region Corners on every beat, twice as many in the last bar
	timeline.beats(avo_bar(9, 1), AVO_BEAT, 14, function(i) {
		carousel_begin();
		carousel_shoot((i < 11) ? 2 : 4);
		avo_shake(2, 5);
	});
	#endregion

	#region Bombs: they appear and explode 2 beats later
	timeline.beats(avo_bar(9, 2), AVO_BEAT * 2, 7, function(i) {
		carousel_begin();

		for (var j = 0; j < array_length(carousel_bombs); j++) {
			with (carousel_bombs[j]) {
				avo_ring(x, y, 9, 4, random(40), 2.6, 0, {scale: 0.6, color: c_yellow});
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

#region 0:24.0 - 0:29.6 Rectangle that gets smaller and dark spots
//Half of the width and height of every size
#macro AVO_RECT_SIZES global.avo_rect_sizes
global.avo_rect_sizes = [[340, 240], [230, 160], [100, 66], [0, 0]];
#macro AVO_RECT_GAP 17 //Pixels between its cherries

function avo_part_rect(timeline) {
	#region Setup
	rect_cherries = []; //"rect_pos" of each one is its place on the rectangle, from 0 to 1
	rect_w = 0;
	rect_h = 0;
	rect_w_goal = 0;
	rect_h_goal = 0;
	rect_steps = 0;
	rect_faked = false;
	rect_colors = [c_red, c_orange, c_yellow];

	rect_begin = function() {
		if (!avo_new_part(13)) {
			return;
		}

		avo_zoom(1);
		avo_background("");
		avo_twin(false);
		avo_vanish(objAvoCherry, 10);
		avo_flash(10);
		avo_clouds(4);
		objPlayer.jump_total = -1;

		//It's 0 unless the song was started later
		var size = clamp(floor((time - avo_bar(13)) / (AVO_BEAT * 4) + 0.001), 0, 2);

		rect_w = AVO_RECT_SIZES[size][0];
		rect_h = AVO_RECT_SIZES[size][1];
		rect_w_goal = rect_w;
		rect_h_goal = rect_h;

		if (abs(objPlayer.x - AVO_INTRO_X) > rect_w - 30 || abs(objPlayer.y - AVO_INTRO_Y) > rect_h - 30) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		var count = rect_count(size);

		for (var i = 0; i < count; i++) {
			rect_cherries[i] = avo_cherry(AVO_INTRO_X, AVO_INTRO_Y, 0, 0, {fade: 20, color: rect_colors[size]});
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
		var side = irandom(3);
		var count = array_length(rect_cherries);
		var middle = round(middles[side] / (2 * (width + height)) * count);

		//On the left and right it's harder to get through because of the gravity
		for (var i = middle - 1; i <= middle + ((side % 2 == 1) ? 2 : 1); i++) {
			with (rect_cherries[(i + count) % count]) {
				harmless = true;
				image_blend = #A87800;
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

		if (size == 3) {
			return;
		}

		var count = rect_count(size);
		var old_count = array_length(rect_cherries);
		var left = [];

		for (var i = 0; i < old_count; i++) {
			var index = array_length(left);

			if (index < count && i >= floor(index * old_count / count)) {
				rect_cherries[i].rect_goal = index / count;
				rect_cherries[i].image_blend = rect_colors[size];
				array_push(left, rect_cherries[i]);
			} else {
				avo_vanish(rect_cherries[i], 10);
			}
		}

		rect_cherries = left;
	};

	//Cherries from a whole side of the room that fly to the other one
	rect_row = function(spacing, spd, color) {
		var side = irandom(3);
		var length = (side % 2 == 0) ? 736 : 544;

		for (var pos = random(spacing); pos < length; pos += spacing) {
			switch (side) {
				case 0: avo_cherry(32 + pos, 40, 270, spd, {scale: 0.7, fade: 6, color: color}); break;
				case 1: avo_cherry(760, 32 + pos, 180, spd, {scale: 0.7, fade: 6, color: color}); break;
				case 2: avo_cherry(32 + pos, 568, 90, spd, {scale: 0.7, fade: 6, color: color}); break;
				case 3: avo_cherry(40, 32 + pos, 0, spd, {scale: 0.7, fade: 6, color: color}); break;
			}
		}
	};
	#endregion

	#region Sizes
	timeline.at(avo_bar(13), function() {
		rect_begin();
	});

	timeline.during(avo_bar(13), avo_bar(16) - 0.03, function() {
		rect_begin();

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
	});

	timeline.at(avo_bar(14), function() {
		rect_begin();
		rect_resize(1, 42);
		avo_shake(5, 10);
	});

	timeline.at(avo_bar(14, 3), function() {
		rect_begin();
		rect_resize(2, 46);
		avo_shake(5, 10);
	});
	#endregion

	#region The fake cherries are the only way out before it closes
	timeline.at(avo_bar(15), function() {
		rect_begin();

		if (!rect_faked) {
			rect_make_fake();
		}
	});

	timeline.at(avo_bar(15, 3), function() {
		rect_begin();
		rect_resize(3, 22);
		avo_clouds(0);
		avo_shake(6, 20);
	});
	#endregion

	#region Attacks from the sides
	timeline.beats(avo_bar(13, 1), AVO_BEAT / 2, 15, function(i) {
		rect_begin();
		rect_row((i < 14) ? 130 : 160, 3.5, (i < 6) ? #FF7070 : ((i < 14) ? #FFB860 : #FFFF90));
	});
	#endregion
}
#endregion

#region 0:29.6 - 0:31.4 Cherries make 1 2 3
function avo_part_numbers(timeline) {
	#region Setup
	numbers_used = [];
	numbers_digits = [
		[".#.", "##.", ".#.", ".#.", "###"],
		["###", "..#", "###", "#..", "###"],
		["###", "..#", "###", "..#", "###"]
	];

	numbers_begin = function() {
		if (!avo_new_part(16)) {
			return;
		}

		avo_zoom(1);
		avo_background("");
		avo_clouds(0);
		objPlayer.jump_total = -1;

		//What's left of the rectangle flies apart
		for (var i = 0; i < array_length(rect_cherries); i++) {
			with (rect_cherries[i]) {
				harmless = true;
				image_blend = #807020; //Darker because they are harmless
				direction = random(360);
				speed = random_range(3, 7);
			}
		}
	};

	//The closest cherries fly to their places in the digit
	numbers_make = function(index) {
		var color = [c_red, c_yellow, c_lime][index];
		var digit = numbers_digits[index];

		for (var i = 0; i < 15; i++) {
			if (string_char_at(digit[i div 3], i % 3 + 1) == ".") {
				continue;
			}

			var goal_x = 400 + (index - 1) * 105 + (i % 3 - 1) * 23;
			var goal_y = 125 + (i div 3) * 23;
			var best = noone;
			var best_dist = 450;

			with (objAvoCherry) {
				var dist = point_distance(x, y, goal_x, goal_y);

				if (dist < best_dist && vanish == 0 && !orbiting && !array_contains(other.numbers_used, id)) {
					best = id;
					best_dist = dist;
				}
			}

			if (best == noone) {
				best = avo_cherry(goal_x + random_range(-120, 120), goal_y + random_range(-40, 120), 0, 0, {fade: 10});
			}

			avo_fly_to(best, goal_x, goal_y, 11, true);

			with (best) {
				harmless = false;
				image_blend = color;
				image_xscale = 1;
				image_yscale = 1;
			}

			array_push(numbers_used, best);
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

		if (point_distance(start_x, start_y, objPlayer.x, objPlayer.y) > 110) {
			avo_cherry(start_x, start_y, random(360), random_range(1, 2.5), {scale: 0.7, fade: 12, color: avo_rainbow(irandom(6))});
		}
	});

	timeline.beats(avo_bar(16, 0.5), AVO_BEAT, 3, function(i) {
		numbers_begin();
		numbers_make(i);
	});

	timeline.beats(avo_bar(16, 1), AVO_BEAT, 3, function() {
		avo_shake(7, 10);
	});

	timeline.at(avo_bar(16, 3.5), function() {
		numbers_begin();
		avo_fly_away(numbers_used, 12);
	});
}
#endregion

#region 0:31.4 - 0:33.3 Circle of 4 colors
#macro AVO_COLORS_RADIUS 235

function avo_part_colors(timeline) {
	#region Setup
	//12 parts with 8 cherries each, every color has 3 of them. The outer circle flies through the middle,
	//so the inner one still has no holes
	colors_list = array_shuffle([c_red, c_orange, c_yellow, c_lime]);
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
				var color = (j div 8) % 4;
				ring[j].image_blend = colors_list[color];
				array_push((i == 0) ? colors_inner[color] : colors_outer[color], ring[j]);
			}
		}
	};

	colors_begin = function() {
		if (avo_new_part(17)) {
			avo_zoom(1);
			objPlayer.jump_total = -1;

			if (!colors_ready) {
				avo_move_player(AVO_INTRO_X, AVO_INTRO_Y + 100);
			}

			colors_make(AVO_COLORS_RADIUS, 1);
		}
	};

	//Two neighboring colors of the inner circle stop in the middle. The edges of the pair disappear,
	//so there is a narrow safe place between both pairs
	colors_gather = function(color) {
		for (var i = 0; i < array_length(colors_inner[color]); i++) {
			var place = (i % 8) + 8 * (color % 2); //From 0 to 15 in its pair

			if (place < 3 || place > 12) {
				avo_vanish(colors_inner[color][i], 6);
				continue;
			}

			var dir = random(360);
			var len = random(22);
			colors_inner[color][i].image_xscale = 0.9;
			colors_inner[color][i].image_yscale = 0.9;
			avo_fly_to(colors_inner[color][i], AVO_INTRO_X + lengthdir_x(len, dir), AVO_INTRO_Y + lengthdir_y(len, dir), 17);
		}
	};

	//Cherries that are going to move on the next hit light up
	colors_warn = function(cherries) {
		for (var i = 0; i < array_length(cherries); i++) {
			with (cherries[i]) {
				glow = 2.5;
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

	//Each one is shown one hit earlier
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
			//Without the edges it's possible to squeeze in between two colors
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

	//2 colors at once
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

#region 0:33.3 - 0:37.0 Black and white, then in colors
#macro AVO_MONO_RADIUS 90

function avo_part_mono(timeline) {
	#region Setup
	mono_ring = [];
	mono_drift = 0; //Speed of the background, it goes the other way than the player looks
	mono_offset = 0;
	mono_colored = false;

	mono_begin = function(colored) {
		if (avo_new_part(18)) {
			avo_zoom(1);
			avo_flash(16);
			instance_destroy(objAvoCherry);
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
			objPlayer.jump_total = -1;
			avo_background("checker");
			avo_mono(1);
			mono_ring = avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 30, AVO_MONO_RADIUS, 0, 0, 0, {scale: 0.8, side: 1});
		}

		if (colored && !mono_colored) {
			mono_colored = true;
			avo_flash(16);
			avo_mono(undefined);
			instance_destroy(objAvoBox);

			with (objAvoBackground) {
				rainbow = true;
			}

			with (objAvoCherry) {
				if (!array_contains(other.mono_ring, id)) {
					side = undefined;
					avo_vanish(id, 8);
				} else {
					//It can touch the player, so it needs a moment before it kills
					side = undefined;
					harmless = false;
					fade = 14;
					image_alpha = 0;
				}
			}
		}
	};

	//Squares of boxes around the middle: 2x2, 4x4, 6x6, 8x8. "ring" is from 0 to 3
	mono_cells = function(ring) {
		var cells = [];

		for (var i = -ring - 1; i <= ring; i++) {
			for (var j = -ring - 1; j <= ring; j++) {
				if (i == -ring - 1 || i == ring || j == -ring - 1 || j == ring) {
					array_push(cells, [AVO_INTRO_X + mono_offset + (i + 0.5) * AVO_BOX_GAP, AVO_INTRO_Y + (j + 0.5) * AVO_BOX_GAP, (i == j || i == -j - 1), i, j]);
				}
			}
		}

		return cells;
	};
	#endregion

	#region The background follows where the player looks
	timeline.during(avo_bar(18), avo_bar(20) - 0.03, function() {
		mono_begin(time >= avo_bar(19));
		mono_drift = approach(mono_drift, -1.4 * objPlayer.xscale, 0.04);
		mono_offset += mono_drift;

		with (objAvoBackground) {
			offset += other.mono_drift;
		}

		with (objAvoBox) {
			drift = other.mono_drift;
		}
	});
	#endregion

	#region 8 hits in black and white
	timeline.beats(avo_bar(18), AVO_BEAT / 2, 8, function(i) {
		mono_begin(false);

		//2 white, 2 black and 4 with both
		var wave = [1, 1, 0, 0, 2, 2, 2, 2][i];

		for (var j = 0; j < array_length(mono_ring); j++) {
			with (mono_ring[j]) {
				side = (wave < 2) ? wave : (j div 5 + i) % 2;
				image_blend = (side == 1) ? c_white : c_black;
			}
		}

		if (i < 6) {
			for (var j = 0; j < 40; j++) {
				var side = (wave < 2) ? wave : (j div 5) % 2;
				var dir = 9 * j + random(9);
				avo_cherry(AVO_INTRO_X + lengthdir_x(AVO_MONO_RADIUS, dir), AVO_INTRO_Y + lengthdir_y(AVO_MONO_RADIUS, dir), dir, random_range(3, 8), {scale: 0.65, side: side});
			}
		} else {
			//The last two are shapes
			var points = avo_points_polygon((i == 6) ? 4 : 3, 12);
			avo_shape_burst(points, AVO_INTRO_X, AVO_INTRO_Y, AVO_MONO_RADIUS * 1.5, random(360), 6, 0, {scale: 0.65, side: i % 2});
		}

		//White squares go outwards and black ones inwards. They are shown one hit before they can kill
		if (i < 7) {
			mono_offset = (mono_offset + AVO_BOX_GAP * 4.5) % AVO_BOX_GAP - AVO_BOX_GAP / 2;

			for (var side = 0; side < 2; side++) {
				var cells = mono_cells((side == 1) ? i % 4 : 3 - i % 4);

				for (var j = 0; j < array_length(cells); j++) {
					avo_box(cells[j][0], cells[j][1], side, 11, 10, mono_drift);
				}
			}
		}

		avo_shake(4, 7);
	});
	#endregion

	#region 8 hits in colors
	timeline.beats(avo_bar(19), AVO_BEAT / 2, 8, function(i) {
		mono_begin(true);
		avo_set_color(mono_ring, avo_rainbow(i));

		if (i < 6) {
			for (var j = 0; j < 20; j++) {
				var dir = 18 * j + random(18);
				avo_cherry(AVO_INTRO_X + lengthdir_x(AVO_MONO_RADIUS, dir), AVO_INTRO_Y + lengthdir_y(AVO_MONO_RADIUS, dir), dir, random_range(3, 7), {scale: 0.7, fade: 6, color: avo_rainbow(i)});
			}
		} else {
			var points = (i == 6) ? avo_points_star(5, 4) : avo_points_heart(40);
			avo_shape_burst(points, AVO_INTRO_X, AVO_INTRO_Y, AVO_MONO_RADIUS * 1.6, 0, 6, 0, {scale: 0.7, color: (i == 6) ? c_yellow : #FF60A0});
		}

		//Only the diagonals are left, every box is an X now
		if (i < 7) {
			mono_offset = (mono_offset + AVO_BOX_GAP * 4.5) % AVO_BOX_GAP - AVO_BOX_GAP / 2;
			var cells = mono_cells(i % 4);

			for (var j = 0; j < array_length(cells); j++) {
				if (cells[j][2]) {
					for (var k = -4; k <= 4; k++) {
						var length = k * 6;
						var opts = {scale: 0.45, fade: 11, life: 22, color: avo_rainbow(i + 3)};
						avo_cherry(cells[j][0] + length, cells[j][1] + length, 0, mono_drift, opts);

						if (k != 0) {
							avo_cherry(cells[j][0] + length, cells[j][1] - length, 0, mono_drift, opts);
						}
					}
				}
			}
		}

		avo_shake(4, 7);
	});
	#endregion

	#region The end of it
	timeline.at(avo_bar(20), function() {
		if (avo_new_part(20)) {
			avo_mono(undefined);
			avo_flash(14);
			avo_background("");
			avo_evaporate();
			instance_destroy(objAvoBox);
			objPlayer.jump_total = 2;
			reset_jumps();
			avo_shake(8, 15);
		}
	});
	#endregion
}
#endregion
