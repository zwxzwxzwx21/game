///Attacks from 1:53 to the end, the list of them is at the top of scrAvoAttacks

#region 1:52.7 - 2:00.0 Chasing a crystal on the platforms
#macro AVO_CLOCK_X 400
#macro AVO_CLOCK_Y 304
#macro AVO_CLOCK_RADIUS 96
#macro AVO_CHASE_OPEN 5796 //Frame when the way out of the second place opens
#macro AVO_SPRING_X 112 //The first block of the second platform, a yellow cherry jumps out of its middle
#macro AVO_SPRING_Y 208
#macro AVO_ARM_TURN 5 //Steps after the player steps on that platform: the blocks start to turn, slide and hit the wall
#macro AVO_ARM_SLIDE 13
#macro AVO_ARM_HIT 16
#macro AVO_SPRING_FLY 15 //The cherry flies up...
#macro AVO_SPRING_BREAK 25 //...and breaks the spikes above
#macro AVO_SHAFT_X 288 //Middle of the way down between the platforms
#macro AVO_SHAFT_HALF 21 //From its middle to the cherries on both sides

//Spikes on the top platform on the beats tapped in the game: [frame, object, x, y when they are out, height].
//The one at the top is shorter, otherwise there would be too little space below it
global.avo_chase_spikes = [[5910, objSpikeUp, 128, 64], [5916, objSpikeUp, 160, 64], [5927, objSpikeDown, 192, 32, 0.7], [5939, objSpikeUp, 224, 64], [5951, objMiniSpikeUp, 192, 80], [5951, objMiniSpikeUp, 208, 80]];

function avo_part_chase(timeline) {
	#region Setup
	chase_hand = [];
	chase_rim = [];
	chase_small = [];
	chase_rows = [0, 1, 0, 1]; //Colors of the falling rows, 0 is black and 1 is white
	chase_gate = [];
	chase_right = []; //Closes the second place on the right
	chase_floor = [];
	chase_shaft = [];
	chase_spikes = []; //All that are moving or out
	chase_locks = []; //The two that close the way to the top platform
	chase_big = noone; //Yellow cherry that breaks the spikes
	chase_push = -1; //Place of the wall that pushes the player to the way out
	chase_step = -1; //Steps since the player stepped on the platform with the yellow circle
	chase_arm = noone;
	chase_trap = false;
	chase_top = -1; //Steps since the player got to the top platform
	chase_fall = 0; //How far the end is, from 0 to 1
	chase_fall_start = 0;
	chase_view = [0, 0];
	chase_crystal = noone;

	//Where the player is at the start of every bar, for starting in the middle
	chase_places = [[410, 343], [180, 279], [110, 279], [106, 87]];

	chase_begin = function() {
		if (!avo_scene(61, 2, "night")) {
			return;
		}

		avo_restore_platforms();
		avo_flash(25);
		instance_destroy(objAvoCherry);

		var bar = (started_here) ? clamp(floor((time - avo_bar(61)) / (AVO_BEAT * 4) + 0.02), 0, 3) : 0;
		var place = chase_places[bar];
		avo_move_player(place[0], place[1]);
		chase_view = (bar == 0) ? [AVO_CLOCK_X, AVO_CLOCK_Y] : [place[0], place[1]];
		chase_floor = avo_floor(42, 758, 562);
		chase_small = [];
		var first = irandom(1);
		var last = irandom(1);
		chase_rows = [first, 1 - first, last, 1 - last];
		chase_gate = [];
		chase_right = [];
		chase_shaft = [];
		chase_spikes = [];
		chase_locks = [];
		chase_big = noone;
		chase_push = -1;
		chase_step = -1;
		chase_arm = noone;
		chase_trap = false;
		chase_top = -1;
		chase_fall = 0;

		//The way over the middle platform is closed, so the only one is down
		chase_block(320, 32, 1, 2);

		if (bar < 3) {
			chase_locks = [chase_spike(objSpikeUp, AVO_SPRING_X - 16, 64, 1), chase_spike(objSpikeDown, AVO_SPRING_X - 16, 32, 1)];
		} else {
			chase_step = 1000;
			chase_block(32, 32, 1, 5);
		}

		//Crystal that shows the way, it flies to its next place
		chase_crystal = avo_draw(AVO_DEPTH_FRONT, -1, function() {
			crystal_x = lerp(crystal_x, goal_x, 0.12);
			crystal_y = lerp(crystal_y, goal_y, 0.12);

			var top = crystal_y - 5 + 4 * dsin(clock * 7);
			var color = make_color_hsv((clock * 3) % 256, 130, 255);
			gpu_set_blendmode(bm_add);
			draw_circle_color(crystal_x, top, 34 + 5 * dsin(clock * 12), merge_color(c_black, color, 0.5), c_black, false);
			gpu_set_blendmode(bm_normal);

			var width = 9 * dcos(clock * 5);
			draw_triangle_color(crystal_x - width, top, crystal_x + width, top, crystal_x, top - 14, color, c_white, c_white, false);
			draw_triangle_color(crystal_x - width, top, crystal_x + width, top, crystal_x, top + 14, c_white, color, color, false);
		}, {crystal_x: place[0], crystal_y: place[1] - 30, goal_x: place[0], goal_y: place[1] - 30}, function() {
			if (clock % 4 == 0) {
				avo_cherry(crystal_x, crystal_y, random(360), random_range(0.5, 1.5), {scale: 0.25, color: avo_random_color(), harmless: true, dim: 0.7, life: 15});
			}

			//The player leaves a trail of fire
			if (clock % 2 == 0) {
				avo_cherry(AVO_PLAYER.x, AVO_PLAYER.y, random_range(60, 120), random_range(0.5, 2), {scale: 0.4, grow: -0.015, color: choose( #FF5020, #FFA020, #FFE040), harmless: true, dim: 0.5, life: 12});
			}
		});
	};

	chase_goal = function(x, y) {
		if (instance_exists(chase_crystal)) {
			chase_crystal.goal_x = x;
			chase_crystal.goal_y = y;
		}
	};

	//Whoever isn't in this place now gets hit by lightning
	chase_check = function(left, top, right, bottom) {
		avo_shake(6, 10);

		if (AVO_PLAYER.x < left || AVO_PLAYER.x > right || AVO_PLAYER.y < top || AVO_PLAYER.y > bottom) {
			avo_strike( #A0E0FF);
		}
	};

	///New solid blocks that look like the platforms, the size is in blocks
	chase_block = function(x, y, width, height) {
		var block = instance_create_layer(x, y, "Blocks", objBlock);
		block.image_xscale = width;
		block.image_yscale = height;
		array_push(scene_blocks, block);

		avo_draw(layer_get_depth(AVO_BLOCK_LAYER) + 1, -1, function() {
			for (var i = 0; i < width; i++) {
				for (var j = 0; j < height; j++) {
					draw_sprite(sprBlock_GuyMetal, 0, left + 32 * i, top + 32 * j);
				}
			}
		}, {left: x, top: y, width: width, height: height});
	};

	///A spike that slides out of a block behind it, x and y are for when it's out
	chase_spike = function(object, x, y, steps, height = 1) {
		var spike = instance_create_depth(x, y, layer_get_depth(AVO_BLOCK_LAYER) + 5, object);
		spike.image_yscale = height;
		var hide = (object == objSpikeDown) ? -32 * height : ((object == objSpikeUp) ? 32 : 16);
		spike.y = y + hide;
		array_push(scene_blocks, spike);
		array_push(chase_spikes, {spike: spike, goal: y, move: hide / steps});
		return spike;
	};

	///Spikes come out of everything around the player, nobody can survive that
	chase_trap_begin = function() {
		if (chase_trap || dead) {
			return;
		}

		chase_trap = true;
		avo_shake(14, 24);
		avo_flash(5, #FF4040);

		avo_draw(layer_get_depth(AVO_BLOCK_LAYER) + 5, -1, function() {
			var out = 32 * min(clock / 4, 1);

			for (var i = 0; i < 25; i++) {
				draw_sprite(sprSpikeDown, 0, 32 * i, out);
				draw_sprite(sprSpikeRight, 0, out, 32 * i);
			}

			for (var column = 0; column < 2; column++) {
				for (var top = 96; top <= 480; top += (column == 0) ? 96 : 128) {
					var left = (column == 0) ? 96 : 320;

					for (var i = 0; i < 5; i++) {
						draw_sprite(sprSpikeUp, 0, left + 32 * i, top - out);
						draw_sprite(sprSpikeDown, 0, left + 32 * i, top + out);
					}

					draw_sprite(sprSpikeLeft, 0, left - out, top);
					draw_sprite(sprSpikeRight, 0, left + 128 + out, top);
				}
			}
		}, {}, function() {
			if (clock == 4) {
				kill_player();
			}
		});
	};

	///Five blocks behind the top platform turn around the first one, slide to the left and close the whole way next to the wall
	chase_arm_begin = function() {
		chase_arm = avo_draw(layer_get_depth(AVO_BLOCK_LAYER) + 3, -1, function() {
			var shiver = (clock < AVO_ARM_TURN) ? random_range(-1.5, 1.5) : 0;

			//Two of them are above the turning point, they come out while it turns
			for (var i = -2; i < 3; i++) {
				var from_pivot = (i < 0) ? 32 * i * grow : 32 * i;
				var mid_x = pivot_x + lengthdir_x(from_pivot, arm_angle) + shiver;
				var mid_y = pivot_y + lengthdir_y(from_pivot, arm_angle) + shiver;
				draw_sprite_ext(sprBlock_GuyMetal, 0, mid_x - lengthdir_x(16, arm_angle) - lengthdir_x(16, arm_angle - 90), mid_y - lengthdir_y(16, arm_angle) - lengthdir_y(16, arm_angle - 90), 1, 1, arm_angle, c_white, 1);
			}
		}, {pivot_x: 112, pivot_y: 112, arm_angle: 0, grow: 0, over: false}, function() {
			if (clock < AVO_ARM_TURN || over) {
				return;
			}

			var turn = clamp((clock - AVO_ARM_TURN) / (AVO_ARM_SLIDE - AVO_ARM_TURN), 0, 1);
			var slide = clamp((clock - AVO_ARM_SLIDE) / (AVO_ARM_HIT - AVO_ARM_SLIDE), 0, 1);
			grow = turn * turn;
			arm_angle = -90 * grow;
			pivot_x = lerp(112, 48, slide * slide);

			//Everything that it touches on its way gets crushed. The player is measured from the middle of the arm
			var off_x = AVO_PLAYER.x - pivot_x;
			var off_y = AVO_PLAYER.y - 2 - pivot_y;
			var along = off_x * dcos(arm_angle) - off_y * dsin(arm_angle);
			var across = off_x * dsin(arm_angle) + off_y * dcos(arm_angle);

			//Whoever is already falling below them is safe
			if (along > -21 - 64 * grow && along < 90 && abs(across) < 21 && AVO_PLAYER.y < 188) {
				kill_player();
			}

			if (clock >= AVO_ARM_HIT) {
				over = true;
				visible = false;

				with (objAvoController) {
					chase_block(32, 32, 1, 5);
				}

				if (!objAvoController.dead && AVO_PLAYER.x < 70 && AVO_PLAYER.y < 204) {
					AVO_PLAYER.x = 70;
				}

				avo_shake(14, 18);

				for (var i = 0; i < 24; i++) {
					avo_cherry(36, random_range(36, 192), random_range(-60, 60), random_range(2, 6), {scale: random_range(0.2, 0.4), color: choose( #B0B0B0, #808080, c_white), harmless: true, dim: 0.8, grav: 0.2, life: 24, trail: 0});
				}
			}
		});
	};

	//Both sides of the way down. It winds to the left and to the right, the first turn is random
	chase_shaft_begin = function() {
		var turn = choose(-1, 1);

		for (var pos = 176; pos < 545; pos += 13) {
			var middle = AVO_SHAFT_X + turn * 17 * dsin((pos - 176) / 200 * 360);

			for (var side = -1; side <= 1; side += 2) {
				array_push(chase_shaft, avo_cherry(middle + side * AVO_SHAFT_HALF, pos, 0, 0, {scale: 0.45, color: (side < 0) ? #FF5060 : #FF9040, glow: 2, fade: 14}));
			}
		}
	};

	///The end of the attack looks like a dream: the picture waves, glows and gets white
	chase_dream_begin = function() {
		avo_draw(AVO_DEPTH_FRONT - 40, -1, function() {
			//A copy, because a picture can't be drawn on itself
			if (!surface_exists(copy)) {
				copy = surface_create(surface_get_width(application_surface), surface_get_height(application_surface));
			}

			surface_copy(copy, 0, 0, application_surface);
			shader_set(shdAvoDream);
			shader_set_uniform_f(uniform_amount, objAvoController.chase_fall);
			shader_set_uniform_f(uniform_time, clock / 50);
			draw_surface_stretched(copy, camera_get_view_x(view_camera[0]), camera_get_view_y(view_camera[0]), camera_get_view_width(view_camera[0]), camera_get_view_height(view_camera[0]));
			shader_reset();
			surface_free(copy);
		}, {copy: -1, uniform_amount: shader_get_uniform(shdAvoDream, "u_amount"), uniform_time: shader_get_uniform(shdAvoDream, "u_time")});
	};
	#endregion

	#region The camera moves on its own all the time, the spikes slide out
	timeline.during(avo_bar(61), avo_bar(65) - 0.03, function() {
		chase_begin();

		var frame = time * AVO_FPS;
		var goal = [chase_view[0], chase_view[1]];
		var zoom = 2.7;

		if (frame < 5700) {
			goal = [AVO_CLOCK_X, AVO_CLOCK_Y];
		} else if (frame < AVO_CHASE_OPEN) {
			goal = [174, 251];
		} else if (!dead) {
			if (chase_fall > 0) {
				goal = [AVO_SHAFT_X, AVO_PLAYER.y + 45];
				zoom = 2.3;
			} else if (chase_top >= 0) {
				goal = [AVO_PLAYER.x + 40, AVO_PLAYER.y];
				zoom = 2.6;
			} else {
				goal = [AVO_PLAYER.x + 35, AVO_PLAYER.y - 15];
			}
		}

		var follow = (chase_fall > 0) ? 0.25 : 0.1;
		chase_view = [lerp(chase_view[0], goal[0], follow), lerp(chase_view[1], goal[1], follow)];
		cam_fixed = [chase_view[0] + 7 * dsin(time * 100), chase_view[1] + 5 * dsin(time * 145 + 40)];
		avo_zoom(zoom);

		for (var i = array_length(chase_spikes) - 1; i >= 0; i--) {
			var move = chase_spikes[i];

			if (instance_exists(move.spike)) {
				move.spike.y = approach(move.spike.y, move.goal, abs(move.move));
			}
		}
	});
	#endregion

	#region Bar 61: a clock around the player, run once around its middle before the hand
	timeline.at(avo_bar(61), function() {
		chase_begin();
		chase_rim = avo_ring(AVO_CLOCK_X, AVO_CLOCK_Y, 40, AVO_CLOCK_RADIUS + 8, 0, 0, 0, {scale: 0.5, color: #FFD0D0, glow: 1.6, fade: 12});
		//Two of its cherries are behind the middle. It kills at once, otherwise it was possible to jump through it at the start
		chase_hand = avo_line(AVO_CLOCK_X - 19.5, AVO_CLOCK_Y, AVO_CLOCK_X + AVO_CLOCK_RADIUS, AVO_CLOCK_Y, 12, 0, 0, 0, {scale: 0.65, color: #FF5050, glow: 2.2});
		avo_orbit(chase_hand, AVO_CLOCK_X, AVO_CLOCK_Y, 0);
	});

	//It ticks on every quarter of a beat. The player starts right in front of it and is back there after 12 of them
	timeline.during(avo_bar(61), avo_bar(61, 3) - 0.03, function() {
		chase_begin();

		var ticks = (time - avo_bar(61)) / AVO_SLOT;
		var angle = 30 - 30 * (floor(ticks) + min(frac(ticks) * 2, 1));

		for (var i = 0; i < array_length(chase_hand); i++) {
			with (chase_hand[i]) {
				orbit_angle = (i < 2) ? angle + 180 : angle;
			}
		}

		//The crystal runs in front of the hand
		chase_goal(AVO_CLOCK_X + lengthdir_x(52, angle - 110), AVO_CLOCK_Y + lengthdir_y(30, angle - 110));
	});

	timeline.at(avo_bar(61, 3), function() {
		chase_begin();
		avo_vanish(chase_rim, 8);

		for (var i = 0; i < array_length(chase_hand); i++) {
			with (chase_hand[i]) {
				orbiting = false;
				direction = random(360);
				speed = 3;
				avo_vanish(id, 20);
			}
		}

		avo_shake(6, 10);
		chase_goal(176, 265);
	});

	//They come from the right, so the only way is to the left
	timeline.at(avo_bar(61, 3.5), function() {
		chase_begin();
		avo_line(590, 262, 590, 346, 5, 180, 4.5, 0, {scale: 0.75, color: #FFB040, glow: 2, life: 60});
	});
	#endregion

	#region Bar 62: closed on the second platform, black and white rows fall from the one above
	timeline.at(avo_bar(62), function() {
		chase_begin();
		chase_gate = avo_line(86, 234, 86, 280, 4, 0, 0, 0, {scale: 0.75, color: #C060FF, glow: 2, fade: 8});
	});

	//The right side closes right behind the player
	timeline.during(avo_bar(62), avo_frame(AVO_CHASE_OPEN), function() {
		chase_begin();

		if (array_length(chase_right) == 0 && ((AVO_PLAYER.x < 244 && AVO_PLAYER.y > 220 && AVO_PLAYER.y < 285) || time > avo_frame(5772))) {
			chase_check(32, 215, 250, 290);
			chase_right = avo_line(266, 234, 266, 280, 4, 0, 0, 0, {scale: 0.75, color: #C060FF, glow: 2, fade: 5});
		}
	});

	//Whole rows of one color, so the player has to shoot to become black or white like the next one.
	//They can be seen inside of the platform for 18 steps before they fall, the first one falls right before bar 62
	timeline.beats(avo_bar(62) - AVO_SLOT - 18 / AVO_FPS, AVO_SLOT * 3, 4, function(row) {
		chase_begin();

		if (mono_side == undefined && !dead) {
			mono_alpha = 1;
			avo_mono(irandom(1));
		}

		for (var i = 0; i < 11; i++) {
			array_push(chase_small, avo_cherry(101 + 15 * i, 213, 270, 3.2, {scale: 0.45, side: chase_rows[row], glow: 2, fade: 12, delay: 18, area: [96, 200, 256, 290]}));
		}
	});

	//The crystal shows which side is going to open
	timeline.at(avo_frame(AVO_CHASE_OPEN - 28), function() {
		chase_begin();
		chase_goal(108, 262);
	});

	//All of them are gone and the way out on the left opens
	timeline.at(avo_frame(AVO_CHASE_OPEN), function() {
		chase_begin();
		avo_vanish(chase_small, 6);
		avo_mono(undefined);
		avo_shake(6, 10);
		chase_goal(70, 200);

		for (var i = 0; i < array_length(chase_gate); i++) {
			avo_fly_to(chase_gate[i], 40 + 14 * i, 308, 4, true); //Can't kill on the way, so it's possible to jump out at once
		}

		//The wall on the right doesn't kill anymore, it pushes the player to the way out
		chase_push = 266;

		for (var i = 0; i < array_length(chase_right); i++) {
			chase_right[i].harmless = true;
			chase_right[i].dim = 0.95;
			chase_right[i].color = #F0D0FF;
		}
	});

	timeline.during(avo_frame(AVO_CHASE_OPEN), avo_frame(AVO_CHASE_OPEN + 32), function() {
		chase_begin();

		if (chase_push < 0) {
			return;
		}

		chase_push = max(chase_push - 18, 118);

		for (var i = 0; i < array_length(chase_right); i++) {
			if (instance_exists(chase_right[i])) {
				chase_right[i].x = chase_push;
			}
		}

		//Up to the edge of the platform
		if (!dead && AVO_PLAYER.x > chase_push - 14 && AVO_PLAYER.x < 266 && AVO_PLAYER.y > 222 && AVO_PLAYER.y < 290) {
			AVO_PLAYER.x = chase_push - 14;
		}
	});

	timeline.at(avo_frame(AVO_CHASE_OPEN + 33), function() {
		chase_begin();
		avo_vanish(chase_right, 10);
	});

	//Whoever hasn't jumped to the next platform is too late
	timeline.at(avo_frame(5880), function() {
		chase_begin();

		if (chase_step < 0) {
			avo_strike( #A0E0FF);
		}
	});
	#endregion

	#region Bar 63: the yellow circle, the blocks that smash into the wall and the way to the top
	timeline.during(avo_frame(AVO_CHASE_OPEN), avo_bar(65) - 0.03, function() {
		chase_begin();

		if (chase_step < 0) {
			var on_platform = (AVO_PLAYER.x > 88 && AVO_PLAYER.x < 264 && abs(AVO_PLAYER.y - 183) < 3 && abs(AVO_PLAYER.vspd) < 0.5);

			//After a death it goes on alone
			if ((on_platform && !dead) || (dead && time > avo_frame(5840))) {
				chase_step = 0;
				chase_arm_begin();
				avo_shake(3, 12);

				//It comes out of the block, for a moment it can't kill yet
				chase_big = avo_cherry(AVO_SPRING_X, AVO_SPRING_Y, 0, 0, {scale: 1.1, color: #FFE040, harmless: true, dim: 0.95});
				chase_big.depth = layer_get_depth(AVO_BLOCK_LAYER) + 4;

				chase_goal(66, 235); //Down
			}

			return;
		}

		chase_step++;

		//The cherry jumps out of the block and then flies up through the next platform
		if (instance_exists(chase_big)) {
			if (chase_step < AVO_SPRING_FLY) {
				chase_big.y = AVO_SPRING_Y - 34 * dsin(90 * min(chase_step / 9, 1));
				chase_big.harmless = (chase_step < 11);
			} else if (chase_step == AVO_SPRING_FLY) {
				with (chase_big) {
					direction = 90;
					speed = 4;
					accel = 1.2;
					speed_max = 20;
					area = [0, 20, 800, 608];
				}
			}
		}

		if (chase_step == AVO_SPRING_BREAK) {
			chase_goal(78, 110);
			avo_shake(9, 14);
			avo_flash(12, #FFE080);
			avo_effects().flash = 0.35; //Weak, the player has to see where they are

			for (var i = 0; i < array_length(chase_locks); i++) {
				instance_destroy(chase_locks[i]);
			}

			for (var i = 0; i < 26; i++) {
				avo_cherry(AVO_SPRING_X + random_range(-14, 14), random_range(36, 92), random(360), random_range(1, 6), {scale: random_range(0.2, 0.45), color: choose( #E0E0E8, #9090A0, #FFE040), harmless: true, dim: 0.9, grav: 0.22, life: 30, trail: 0});
			}
		}

		//Not the way
		if (chase_step > 5 && chase_step < 900 && AVO_PLAYER.x > ((chase_step < 20) ? 120 : 150) && AVO_PLAYER.x < 270 && AVO_PLAYER.y > 128 && AVO_PLAYER.y < 192) {
			chase_trap_begin();
		}

		#region The top platform and the way down
		if (chase_top < 0) {
			if ((AVO_PLAYER.y < 96 && AVO_PLAYER.x > 92 && chase_step > AVO_SPRING_BREAK) || (dead && chase_step == AVO_SPRING_BREAK + 6)) {
				chase_top = 0;
				chase_shaft_begin();
				chase_goal(240, 74);
			}

			return;
		}

		chase_top++;

		//Red cherries follow the player like the ones from the second attack
		if (chase_top > 4 && chase_top % 2 == 0 && chase_fall == 0) {
			var red = avo_cherry(33, random_range(38, 90), 0, random_range(2.5, 3.1), {sprite: sprAvoBubble, frame: irandom_range(2, 5), scale: random_range(0.6, 0.95), area: [32, 20, 318, 100]});
			red.depth = layer_get_depth(AVO_BLOCK_LAYER) + 6; //From behind the blocks
		}

		if (chase_fall == 0 && !dead && AVO_PLAYER.x > 260 && AVO_PLAYER.y > 96) {
			chase_fall = 0.01;
			AVO_PLAYER.jump_left = 0; //No more jumps on the way down
			avo_vanish(chase_floor, 10);
			avo_shake(6, 10);
			chase_goal(AVO_SHAFT_X, 540);
			chase_dream_begin();
			chase_fall_start = time;
		}

		if (chase_fall > 0) {
			chase_fall = clamp((time - chase_fall_start) / (avo_bar(65) - 0.06 - chase_fall_start), 0.01, 1);

			//Nothing can be seen anymore, so it can't kill
			if (chase_fall > 0.8) {
				for (var i = 0; i < array_length(chase_shaft); i++) {
					with (chase_shaft[i]) {
						harmless = true;
						dim = 0.9;
					}
				}
			}
		}
		#endregion
	});

	//The cherries from the left follow the player up
	timeline.at(avo_frame(5915), function() {
		chase_begin();

		for (var i = 0; i < array_length(chase_gate); i++) {
			avo_fly_to(chase_gate[i], 42 + 15 * i, 206, 11);
		}
	});
	#endregion

	#region Bar 64: spikes on every tapped beat, the player has to jump between them
	for (var i = 0; i < array_length(global.avo_chase_spikes); i++) {
		//Its tip can be seen a bit earlier, it can't kill yet
		timeline.at(avo_frame(global.avo_chase_spikes[i][0] - 10), function(index) {
			chase_begin();

			var data = global.avo_chase_spikes[index];
			var height = (array_length(data) > 4) ? data[4] : 1;
			var size = sprite_get_height(object_get_sprite(data[1])) * height;

			avo_draw(layer_get_depth(AVO_BLOCK_LAYER) + 5, 10, function() {
				draw_sprite_ext(sprite, 0, left, top + side * (size - min(clock, 6)), 1, height, 0, c_white, 1);
			}, {sprite: object_get_sprite(data[1]), left: data[2], top: data[3], size: size, height: height, side: (data[1] == objSpikeDown) ? -1 : 1});
		}, i);

		timeline.at(avo_frame(global.avo_chase_spikes[i][0]), function(index) {
			chase_begin();

			var data = global.avo_chase_spikes[index];
			chase_spike(data[1], data[2], data[3], 2, (array_length(data) > 4) ? data[4] : 1);
			avo_shake(5, 7);
		}, i);
	}

	timeline.at(avo_frame(5938), function() {
		chase_begin();

		if (chase_top < 0) {
			avo_strike( #A0E0FF);
		}
	});

	timeline.at(avo_frame(5980), function() {
		chase_begin();

		if (chase_fall == 0) {
			avo_strike( #A0E0FF);
		}
	});
	#endregion
}
#endregion

#region 2:00.0 - 2:07.4 Inside of an arcade machine: take the bomb and bring it to the boss
//Edges of the screen of the machine
#macro AVO_ARCADE global.avo_arcade
global.avo_arcade = [96, 70, 704, 470];

function avo_part_arcade(timeline) {
	#region Setup
	arcade_walls = [];
	arcade_boss = [];
	arcade_bomb = false; //Does the player have it
	arcade_item = noone;

	arcade_boss_shape = [
		"  #     #  ",
		"   #   #   ",
		"  #######  ",
		" ## ### ## ",
		"###########",
		"# ####### #",
		"# #     # #",
		"   ## ##   "
	];

	arcade_begin = function() {
		if (!avo_scene(65, 2)) {
			return;
		}

		avo_flash(16);
		instance_destroy(objAvoCherry);
		layer_set_visible(AVO_BLOCK_LAYER, false);

		//Walls around the screen
		var area = AVO_ARCADE;
		var walls = [
			[area[0] - 32, area[1] - 32, area[2] + 32, area[1]],
			[area[0] - 32, area[3], area[2] + 32, area[3] + 32],
			[area[0] - 32, area[1], area[0], area[3]],
			[area[2], area[1], area[2] + 32, area[3]]
		];

		for (var i = 0; i < 4; i++) {
			var wall = instance_create_layer(walls[i][0], walls[i][1], "Blocks", objBlock);
			wall.image_xscale = (walls[i][2] - walls[i][0]) / 32;
			wall.image_yscale = (walls[i][3] - walls[i][1]) / 32;
			array_push(arcade_walls, wall);
		}

		avo_draw(AVO_DEPTH_BACK, -1, avo_arcade_draw, {stick: 0});

		//Lines of an old screen
		avo_draw(AVO_DEPTH_FRONT - 5, -1, function() {
			draw_set_alpha(0.16);
			draw_set_color(c_black);

			for (var i = AVO_ARCADE[1]; i < AVO_ARCADE[3]; i += 4) {
				draw_rectangle(AVO_ARCADE[0], i, AVO_ARCADE[2], i + 1, false);
			}

			draw_set_alpha(0.07);
			draw_set_color(c_white);
			var line_y = AVO_ARCADE[1] + (clock * 3) % (AVO_ARCADE[3] - AVO_ARCADE[1] - 30);
			draw_rectangle(AVO_ARCADE[0], line_y, AVO_ARCADE[2], line_y + 30, false);
		});

		//The second half of it, when the song was started there
		var late = (time > avo_bar(67) - 0.03);
		avo_move_player((late) ? 130 : 560, area[3] - 9);
		arcade_bomb = late;

		for (var i = 0; i < array_length(arcade_boss_shape); i++) {
			for (var j = 0; j < string_length(arcade_boss_shape[i]); j++) {
				if (string_char_at(arcade_boss_shape[i], j + 1) == "#") {
					var cherry = avo_cherry(645 + (j - 5) * 9.5, 170 + i * 9.5, 0, 0, {scale: 0.45, color: #60FF60, glow: 1.5});
					cherry.boss_y = cherry.y;
					array_push(arcade_boss, cherry);
				}
			}
		}

		arcade_item = avo_draw(AVO_DEPTH_FRONT, -1, function() {
			draw_set_color(#303040);
			draw_circle(item_x, item_y, 10, false);
			draw_set_color(c_white);
			draw_circle(item_x, item_y, 10, true);
			draw_circle(item_x - 3, item_y - 3, 2, false);
			draw_line_width(item_x + 6, item_y - 7, item_x + 11, item_y - 13, 2);
			draw_set_color((clock % 6 < 3) ? c_yellow : c_red);
			draw_circle(item_x + 12, item_y - 14, 3 + clock % 3, false);

			if (!objAvoController.arcade_bomb) {
				draw_set_alpha(0.5 + 0.5 * dsin(clock * 10));
				draw_set_color(c_yellow);
				draw_circle(item_x, item_y, 20 + clock % 20, true);
			}
		}, {item_x: 130, item_y: area[3] - 14}, function() {
			if (objAvoController.arcade_bomb) {
				item_x = lerp(item_x, AVO_PLAYER.x - 12 * AVO_PLAYER.xscale, 0.3);
				item_y = lerp(item_y, AVO_PLAYER.y - 18, 0.3);
			} else if (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, item_x, item_y) < 26) {
				objAvoController.arcade_bomb = true;
				avo_flash(5, c_yellow);
				audio_play_sound(sndItem, 0, false);
			}
		});
	};

	//Place where a cross comes out: 3 cherries close to each other in each of the 4 directions, always turned in another way
	arcade_cross = function() {
		var cross_x, cross_y;

		do {
			cross_x = random_range(AVO_ARCADE[0] + 40, 570);
			cross_y = random_range(AVO_ARCADE[1] + 50, AVO_ARCADE[3] - 96 - 40); //All of it is at least 3 blocks above the floor
		} until (point_distance(cross_x, cross_y, AVO_PLAYER.x, AVO_PLAYER.y) > 80);

		var color = choose( #60E0FF, #FF70E0, #FFE050);
		var angle = random(90);

		avo_draw(AVO_DEPTH_FRONT, 30, function() {
			gpu_set_blendmode(bm_add);
			draw_circle_color(cross_x, cross_y, (26 + 5 * dsin(clock * 16)) * min(clock / 10, life / 10, 1), merge_color(c_black, color, 0.6), c_black, false);
			gpu_set_blendmode(bm_normal);
		}, {cross_x: cross_x, cross_y: cross_y, color: color});

		//They wait for a whole beat and then fly together
		for (var i = 0; i < 3; i++) {
			avo_ring(cross_x, cross_y, 4, 13 + 12.5 * i, angle, 4.5, 0, {scale: 0.6, color: color, glow: 2, fade: 20, delay: 23, area: AVO_ARCADE});
		}
	};

	//Tower of cherries that slides in from the right: so many of them from the floor up and from the top down
	arcade_tower = function(bottom, top) {
		var tower_x = AVO_ARCADE[2] - 10;
		var opts = {scale: 0.75, color: #FF60A0, glow: 2, fade: 14, delay: 14, area: AVO_ARCADE};

		for (var i = 0; i < 2; i++) {
			var count = (i == 0) ? bottom : top;

			if (count == 0) {
				continue;
			}

			var from = (i == 0) ? AVO_ARCADE[3] - 8 : AVO_ARCADE[1] + 8;
			var to = from + ((i == 0) ? -14 : 14) * (count - 1);
			avo_line(tower_x, from, tower_x, to, count, 180, 5, 0, opts);

			//Its end is wider
			avo_cherry(tower_x - 6, to, 180, 5, opts);
			avo_cherry(tower_x + 6, to, 180, 5, opts);
		}
	};
	#endregion

	#region The boss flies up and down a bit all the time
	timeline.during(avo_bar(65), avo_bar(68, 3) - 0.03, function() {
		arcade_begin();

		for (var i = 0; i < array_length(arcade_boss); i++) {
			with (arcade_boss[i]) {
				y = boss_y + 22 * dsin(other.time * 110);
			}
		}
	});
	#endregion

	#region Bars 65 and 66: crosses, the bomb is on the other side
	timeline.beats(avo_bar(65), AVO_BEAT, 6, function(i) {
		arcade_begin();

		repeat ((i < 2) ? 1 : 2) {
			arcade_cross();
		}

		avo_shake(3, 6);
	});
	#endregion

	#region Bars 67 and 68: platforms, towers of cherries come from the right
	arcade_towers = [
		//Beat, cherries from the floor, cherries from the top
		[0, 3, 0],
		[1, 3, 0],
		[2, 0, 23], //The way is only on the floor
		[3, 5, 13], //Only above the platforms
		[4, 3, 0],
		[5, 7, 9],
		[6, 3, 0]
	];

	timeline.at(avo_bar(67), function() {
		arcade_begin();

		for (var i = 0; i < 3; i++) {
			avo_platform(135 + 150 * i, 225 + 150 * i, 410, #70FF70);
		}
	});

	for (var i = 0; i < array_length(arcade_towers); i++) {
		timeline.at(avo_bar(67, arcade_towers[i][0]), function(index) {
			arcade_begin();
			arcade_tower(arcade_towers[index][1], arcade_towers[index][2]);
			avo_shake(4, 8);
		}, i);
	}

	//The boss prepares something that can't be avoided
	timeline.at(avo_bar(68), function() {
		arcade_begin();

		avo_draw(AVO_DEPTH_FRONT, 70, function() {
			var part = min(clock / 70, 1);
			gpu_set_blendmode(bm_add);
			draw_circle_color(645, 205, 30 + 110 * part + random(8), merge_color(c_black, #FF3030, part), c_black, false);
			gpu_set_blendmode(bm_normal);
		});
	});

	timeline.at(avo_bar(68, 3), function() {
		arcade_begin();

		if (!arcade_bomb) {
			avo_strike( #FF3030, 645, 205);
			return;
		}

		//The bomb flies to the boss and destroys the whole machine
		instance_destroy(arcade_item);

		for (var i = 0; i < array_length(arcade_boss); i++) {
			with (arcade_boss[i]) {
				harmless = true;
				direction = random(360);
				speed = random_range(3, 10);
				avo_vanish(id, 30);
			}
		}

		repeat (40) {
			avo_cherry(645, 205, random(360), random_range(2, 12), {scale: random_range(0.6, 1.8), color: choose( #FF5020, #FFA020, #FFE040), harmless: true, dim: 0.8, life: 25, glow: 2.5});
		}

		avo_flash(20, #FFE0A0);
		avo_shake(14, 40);
	});
	#endregion
}

///Draws the arcade machine around its screen
function avo_arcade_draw() {
	var left = AVO_ARCADE[0];
	var top = AVO_ARCADE[1];
	var right = AVO_ARCADE[2];
	var bottom = AVO_ARCADE[3];

	//The machine
	draw_rectangle_color(0, 0, room_width, room_height, #0A0814, #0A0814, #1C1030, #1C1030, false);
	draw_set_color(#3A1C6A);
	draw_primitive_begin(pr_trianglefan);
	draw_vertex(50, 0);
	draw_vertex(750, 0);
	draw_vertex(770, 480);
	draw_vertex(800, 608);
	draw_vertex(0, 608);
	draw_vertex(30, 480);
	draw_primitive_end();
	draw_set_color(#20103C);
	draw_rectangle(left - 22, top - 16, right + 22, bottom + 16, false);

	//Title with lights around it
	draw_set_color(#FF3080);
	draw_rectangle(left, 6, right, 48, false);
	draw_set_font(fntMenu2);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_set_color(c_white);
	draw_text_outline(room_width / 2, 27, "I WANNA AVOID THE MACHINE", c_black);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);

	for (var i = 0; i < 30; i++) {
		draw_set_color(((i + clock div 6) % 3 == 0) ? #FFF080 : #803040);
		draw_circle(left + 10 + i * 20.3, 6, 3, false);
		draw_circle(left + 10 + i * 20.3, 48, 3, false);
	}

	//The screen
	draw_rectangle_color(left, top, right, bottom, #061810, #061810, #0A3020, #0A3020, false);
	draw_set_color(#18583C);

	for (var i = left; i <= right; i += 38) {
		draw_line(i, top, i, bottom);
	}

	for (var i = top; i <= bottom; i += 40) {
		draw_line(left, i, right, i);
	}

	//The stick and the buttons do what the player does
	draw_set_color(#2A1450);
	draw_rectangle(0, 492, room_width, 608, false);
	stick = lerp(stick, (is_held(global.controls.right) ? 1 : 0) - (is_held(global.controls.left) ? 1 : 0), 0.3);
	draw_set_color(#101018);
	draw_circle(230, 565, 34, false);
	draw_set_color(#A0A0B0);
	draw_line_width(230, 565, 230 + stick * 28, 518, 9);
	draw_set_color(#FF3030);
	draw_circle(230 + stick * 28, 514, 17, false);
	draw_set_color(#FF9090);
	draw_circle(225 + stick * 28, 509, 5, false);

	var colors = [ #FFD030, #30C0FF, #40FF60, #FF60D0];

	for (var i = 0; i < 4; i++) {
		var pressed = (i == 0 && is_held(global.controls.jump)) || (i == 1 && is_held(global.controls.shoot));
		var button_x = 470 + 62 * i;
		var button_y = 556 - 14 * (i % 2);
		draw_set_color(#101018);
		draw_circle(button_x, button_y + 4, 23, false);
		draw_set_color((pressed) ? c_white : colors[i]);
		draw_circle(button_x, button_y + ((pressed) ? 3 : 0), 19, false);
	}
}
#endregion

#region 2:07.4 - 2:09.3 Short break
function avo_part_break(timeline) {
	break_begin = function() {
		if (!avo_scene(69, 2, "stars")) {
			return;
		}

		for (var i = 0; i < array_length(arcade_walls); i++) {
			instance_destroy(arcade_walls[i]);
		}

		arcade_walls = [];
		avo_flash(20);
		avo_shake(12, 25);

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		//What's left of the machine falls down
		with (objAvoCherry) {
			harmless = true;
			direction = random_range(30, 150);
			speed = random_range(2, 8);
			gravity = 0.3;
			spin = random_range(-5, 5);
		}

		repeat (60) {
			avo_cherry(random_range(96, 704), random_range(70, 470), random_range(40, 140), random_range(1, 6), {scale: random_range(0.4, 1.4), grav: 0.25, color: choose( #3A1C6A, #FF3080, #A0A0B0, #FFD030), harmless: true, dim: 0.8});
		}
	};

	timeline.at(avo_bar(69), function() {
		break_begin();
	});

	timeline.beats(avo_bar(69, 1), AVO_BEAT, 3, function(i) {
		break_begin();
		avo_text(["FINAL", "ROUND", "GO!"][i], AVO_INTRO_X, 220 + 70 * (i % 2), 1.3, 22, [ #FFE040, #FF6040, #40FF80][i], 6);
		avo_shake(8, 12);
	});
}
#endregion

#region 2:09.3 - 2:22.2 Three big cherries
#macro AVO_BIG_RADIUS 125 //Of the triangle

function avo_part_big(timeline) {
	#region Setup
	big = [noone, noone, noone];
	big_colors = [ #FF4040, #FFA030, #FFF040];
	big_chain = [];
	big_angle = 90; //Where the triangle points
	big_triangle = false;

	big_begin = function() {
		if (!avo_scene(70, -1, "tunnel")) {
			return;
		}

		if (started_here) {
			avo_move_player(AVO_INTRO_X, 480);
		}

		avo_vanish(objAvoCherry, 15);
	};

	big_make = function(index) {
		if (!instance_exists(big[index])) {
			var start_x = [110, 690, 400][index];
			big[index] = avo_cherry(start_x, 110, (index == 0) ? -35 : 215, 5.5, {scale: 3.2, color: big_colors[index], glow: 1.8, fade: 12, bounces: -1, area: [32, 32, 768, 576]});
		}
	};

	//Places of the triangle's corners
	big_place = function(index) {
		var dir = big_angle + 120 * index;
		return [AVO_INTRO_X + lengthdir_x(AVO_BIG_RADIUS, dir), AVO_INTRO_Y + lengthdir_y(AVO_BIG_RADIUS, dir)];
	};
	#endregion

	#region Bar 70: very fast fans, then two big cherries that bounce around
	timeline.beats(avo_bar(70), AVO_SLOT * 2, 4, function(i) {
		big_begin();

		var start_x = (i % 2 == 0) ? random_range(60, 250) : random_range(550, 740);
		avo_fan(start_x, 40, 7, avo_aim(start_x, 40), 80, 10, {scale: 0.8, color: avo_rainbow(i), glow: 2});
		avo_shake(5, 6);
	});

	timeline.beats(avo_bar(70, 2), AVO_BEAT, 2, function(i) {
		big_begin();
		big_make(i);
		avo_shake(8, 10);
	});

	timeline.every(avo_bar(70, 2.5), avo_bar(71, 3), 0.11, function(i) {
		big_begin();

		with (big[i % 2]) {
			if (point_distance(x, y, AVO_PLAYER.x, AVO_PLAYER.y) > 90) {
				avo_cherry(x, y, random(360), random_range(2, 4), {scale: 0.65, color: image_blend, grav: 0.04, fade: 5});
			}
		}
	});
	#endregion

	#region Bars 71 to 74: all three make a triangle
	timeline.at(avo_bar(71, 3), function() {
		big_begin();

		for (var i = 0; i < 3; i++) {
			big_make(i);
			var place = big_place(i);
			avo_fly_to(big[i], place[0], place[1], 21, true);
			big[i].bounces = 0;
		}

		avo_shake(6, 10);
	});

	timeline.at(avo_bar(72), function() {
		big_begin();

		for (var i = 0; i < 3; i++) {
			big_make(i);
			big[i].speed = 0;
			big[i].bounces = 0;
		}

		big_triangle = true;

		//Chains between them
		for (var i = 0; i < 27; i++) {
			array_push(big_chain, avo_cherry(AVO_INTRO_X, AVO_INTRO_Y, 0, 0, {scale: 0.45, color: c_white, harmless: true, dim: 0.6, fade: 10}));
		}

		avo_shake(9, 14);
	});

	timeline.during(avo_bar(72), avo_bar(74, 3), function() {
		big_begin();

		//Started in the middle of it
		if (!big_triangle) {
			return;
		}

		//Turns to the player, but slowly
		big_angle += clamp(angle_difference(point_direction(AVO_INTRO_X, AVO_INTRO_Y, AVO_PLAYER.x, AVO_PLAYER.y), big_angle), -1.1, 1.1);

		for (var i = 0; i < 3; i++) {
			var place = big_place(i);
			var next = big_place((i + 1) % 3);

			with (big[i]) {
				x = place[0];
				y = place[1];
				image_xscale = 2.6 + 0.6 * power(1 - frac((other.time - AVO_FIRST_BEAT) / AVO_BEAT), 2);
			}

			for (var j = 0; j < 9; j++) {
				with (big_chain[i * 9 + j]) {
					x = lerp(place[0], next[0], (j + 1) / 10);
					y = lerp(place[1], next[1], (j + 1) / 10);
				}
			}
		}
	});

	//Cherries from outside that fly where the triangle points
	timeline.beats(avo_bar(72), AVO_BEAT / 2, 20, function() {
		big_begin();

		for (var pos = -420 + random(105); pos < 420; pos += 105) {
			var start_x = AVO_INTRO_X + lengthdir_x(520, big_angle + 180) + lengthdir_x(pos, big_angle + 90);
			var start_y = AVO_INTRO_Y + lengthdir_y(520, big_angle + 180) + lengthdir_y(pos, big_angle + 90);
			avo_cherry(start_x, start_y, big_angle, 5.5, {scale: 0.75, color: #FFF080, glow: 2, area: [-400, -400, 1200, 1008], life: 190});
		}
	});

	timeline.beats(avo_bar(72, 2), AVO_BEAT * 2, 3, function(i) {
		big_begin();

		with (big[i]) {
			avo_shape_burst((i % 2 == 0) ? avo_points_circle(12) : avo_points_star(5, 2), x, y, 12, random(360), 3.2, 50, {scale: 0.65, color: image_blend});
		}

		avo_shake(6, 10);
	});

	//Each one explodes into another shape
	timeline.beats(avo_bar(74), AVO_BEAT, 3, function(i) {
		big_begin();

		var shapes = [avo_points_star(5, 2), avo_points_heart(22), avo_points_polygon(3, 5)];

		if (instance_exists(big[i])) {
			avo_shape_burst(shapes[i], big[i].x, big[i].y, 12, random_range(-20, 20), 4.5, 50, {scale: 0.7, color: big_colors[i], glow: 2});
			avo_vanish(big[i], 6);
		}

		for (var j = i * 9; j < min((i + 1) * 9, array_length(big_chain)); j++) {
			avo_vanish(big_chain[j], 10);
		}

		avo_flash(6, big_colors[i]);
		avo_shake(10, 12);
	});
	#endregion

	#region Bars 75 and 76: two flowers that turn against each other, with rings on the beats
	timeline.every(avo_bar(75), avo_bar(76, 3), 0.11, function(i) {
		big_begin();

		if (point_distance(AVO_PLAYER.x, AVO_PLAYER.y, AVO_INTRO_X, AVO_INTRO_Y) > 70) {
			avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 3, 8, i * 9, 3.4, 0, {scale: 0.75, color: #40E0FF, glow: 2});
			avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 3, 8, 60 - i * 9, 3.4, 0, {scale: 0.75, color: #FF50C0, glow: 2});
		}
	});

	timeline.beats(avo_bar(75), AVO_BEAT * 2, 4, function() {
		big_begin();
		avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 14, 8, random(25), 5.5, 0, {scale: 0.9, color: #FFF080, glow: 2});
		avo_shake(8, 12);
	});
	#endregion
}
#endregion

#region 2:22.1 - 2:29.6 Miku shoots across the whole room, then the screen is split into 3 parts and the other two are played
#macro AVO_SPLIT_BAR 76.9375 //The last tapped beat before bar 77, frame 7104
#macro AVO_SPLIT_STEP (AVO_BEAT * 16 / 3) //Seconds for a third of the 4 bars
#macro AVO_SPLIT_WIDTH (736 / 3)

#macro AVO_BOSS_X 660
#macro AVO_BOSS_Y 320 //Where the shots come from
#macro AVO_BOSS_SCALE 1.12
#macro AVO_BOSS_STRIPS 20 //Violet strips on every beat, 3 cherries in each one
#macro AVO_BOSS_STRIP_SPEED 9
#macro AVO_BOSS_APPLES 3 //Big green ones on every beat
#macro AVO_BOSS_PIECES 10 //Cherries that fly out of a big one

function avo_part_split(timeline) {
	#region Setup
	split_now = -1;
	split_area = undefined;
	split_cross = [];
	split_wall = noone;
	split_boss = noone;
	split_apples = [];
	split_pulse = 0;

	split_begin = function(index) {
		var first = avo_scene(AVO_SPLIT_BAR, -1, "miku");

		if (split_now == index) {
			return;
		}

		var before = split_now;
		split_now = index;

		//The first one uses the whole room, but the player can't leave the left part
		if (index == 0) {
			avo_vanish(objAvoCherry, 12);
			avo_flash(10);
			split_area = [32, 32, round(32 + AVO_SPLIT_WIDTH), 576];
			split_wall = instance_create_layer(split_area[2], 32, "Blocks", objBlock);
			split_wall.image_yscale = 544 / 32;
			array_push(scene_blocks, split_wall); //Also removed when the attack starts again
			avo_move_player(32 + AVO_SPLIT_WIDTH / 2, 304);
			avo_small_player(true);
			split_boss = avo_draw(AVO_DEPTH_BACK, -1, avo_boss_draw);
			return;
		}

		if (first || before == 0) {
			//The whole room turns grey, the last part is only noise until it's played
			avo_screen_freeze((first) ? 1 : 12);
			avo_flash(12);

			with (split_wall) {
				instance_destroy();
			}

			with (split_boss) {
				instance_destroy();
			}

			avo_draw(AVO_DEPTH_FRONT - 5, -1, function() {
				for (var i = objAvoController.split_now + 1; i < 3; i++) {
					var left = 32 + AVO_SPLIT_WIDTH * i;
					draw_set_color(#101014);
					draw_rectangle(left, 32, left + AVO_SPLIT_WIDTH, 576, false);

					repeat (170) {
						var spot_x = left + random(AVO_SPLIT_WIDTH - 40);
						var spot_y = 32 + random(540);
						var light = irandom_range(30, 120);
						draw_set_color(make_color_rgb(light, light, light + 10));
						draw_rectangle(spot_x, spot_y, spot_x + random(40), spot_y + 3, false);
					}

					draw_set_color(c_white);
					draw_set_font(fntTitle);
					draw_set_halign(fa_center);
					draw_set_valign(fa_middle);
					draw_text_outline(left + AVO_SPLIT_WIDTH / 2 + random_range(-2, 2), 304 + random_range(-2, 2), string(i + 1), c_black);
					draw_set_halign(fa_left);
					draw_set_valign(fa_top);
				}
			});
		} else {
			avo_screen_freeze_panel(12);
		}

		instance_destroy(objAvoCherry);

		var left = round(32 + AVO_SPLIT_WIDTH * index);
		var middle = left + AVO_SPLIT_WIDTH / 2;
		split_area = avo_screen_panel(left, round(left + AVO_SPLIT_WIDTH), ["room", "fall", "room"][index]);
		avo_shake(8, 12);
		avo_move_player(middle, (index == 1) ? 460 : 480);

		if (index == 1) {
			//Cross that turns in the middle
			for (var i = 0; i < 4; i++) {
				split_cross = array_concat(split_cross, avo_line(middle + lengthdir_x(14, 90 * i), 304 + lengthdir_y(14, 90 * i), middle + lengthdir_x(84, 90 * i), 304 + lengthdir_y(84, 90 * i), 5, 0, 0, 0, {scale: 0.75, color: #FF60A0, glow: 2, fade: 12}));
			}

			avo_orbit(split_cross, middle, 304, 2.4);
		}

		avo_small_player(index == 2);
	};

	//The big green ones burst into small ones that fly everywhere
	split_burst = function() {
		for (var i = 0; i < array_length(split_apples); i++) {
			with (split_apples[i]) {
				for (var j = 0; j < AVO_BOSS_PIECES; j++) {
					avo_cherry(x, y, 360 / AVO_BOSS_PIECES * j + random_range(-14, 14), random_range(5.5, 8.5), {scale: 0.8, color: #38E878, glow: 2});
				}

				instance_destroy();
			}
		}

		split_apples = [];
	};
	#endregion

	#region 1: Miku comes in from the right and shoots, the violet strips and the green ones follow the 8 tapped beats (frames 7156 - 7237)
	timeline.at(avo_bar(AVO_SPLIT_BAR), function() {
		split_begin(0);
	});

	timeline.beats(avo_bar(77, 2), AVO_BEAT / 2, 8, function() {
		split_begin(0);
		split_burst();
		split_pulse = 1;

		var turn = random(360);

		for (var i = 0; i < AVO_BOSS_STRIPS; i++) {
			var dir = turn + 360 / AVO_BOSS_STRIPS * i;

			for (var j = 0; j < 3; j++) {
				var dist = 12 + 18 * j;
				avo_cherry(AVO_BOSS_X + lengthdir_x(dist, dir), AVO_BOSS_Y + lengthdir_y(dist, dir), dir, AVO_BOSS_STRIP_SPEED, {scale: 0.75, color: #9A4CFF, glow: 2});
			}
		}

		//They grow until the next beat
		repeat (AVO_BOSS_APPLES) {
			array_push(split_apples, avo_cherry(AVO_BOSS_X + random_range(-90, 80), AVO_BOSS_Y + random_range(-50, 130), random(360), 1.2, {scale: 0.6, grow: 0.15, color: #28C860, glow: 1.6}));
		}
	});

	timeline.at(avo_bar(78, 2), function() {
		split_begin(0);
		split_burst();
	});

	//A red fountain upside down: from the top of the player's part to the bottom, it spreads a bit to the sides
	timeline.every(avo_bar(77, 2), avo_bar(78, 2.5), 0.06, function() {
		split_begin(0);
		var side = random_range(-2.3, 2.3);
		var down = random_range(2, 4);
		avo_cherry((split_area[0] + split_area[2]) / 2 + random_range(-6, 6), split_area[1], point_direction(0, 0, side, down), point_distance(0, 0, side, down), {scale: 0.75, color: #FF3C48, glow: 2, grav: 0.15, area: split_area});
	});
	#endregion

	timeline.at(avo_bar(78, 3), function() {
		split_begin(1);
	});

	timeline.at(avo_bar(77) + AVO_SPLIT_STEP * 2, function() {
		split_begin(2);
	});

	#region 2: rings around the turning cross
	timeline.beats(avo_bar(79), AVO_BEAT, 3, function() {
		split_begin(1);
		var middle = (split_area[0] + split_area[2]) / 2;
		avo_ring(middle, 304, 10, 4, random(36), 3.2, 0, {scale: 0.65, color: #80E0FF, glow: 2, curve: choose(-0.6, 0.6), area: split_area, life: 110});
		avo_shake(5, 8);
	});
	#endregion

	#region 3: the player is only a dot, but there are a lot more cherries
	timeline.every(avo_bar(77) + AVO_SPLIT_STEP * 2 + 0.2, avo_bar(AVO_ENDING_BAR) - 0.15, 0.09, function(i) {
		split_begin(2);
		var middle = (split_area[0] + split_area[2]) / 2;
		avo_ring(middle + 60 * dsin(i * 11), 130, 5, 4, i * 17, 3.6, 0, {scale: 0.45, color: avo_rainbow(i / 3), area: split_area});
	});
	#endregion
}

///Miku of the first part, drawn behind the player
function avo_boss_draw() {
	var song_time = objAvoController.time;
	var start = avo_bar(AVO_SPLIT_BAR);
	var pulse = objAvoController.split_pulse;
	objAvoController.split_pulse = max(pulse - 0.09, 0);

	//Darker than the background of attack 19, a bit brighter on every beat
	draw_set_color(c_black);
	draw_set_alpha(0.62 - 0.16 * pulse);
	draw_rectangle(0, 0, room_width, room_height, false);
	draw_set_alpha(1);

	//The part for the player
	var right = 32 + AVO_SPLIT_WIDTH;
	draw_rectangle_color(32, 32, right, 576, #101C2C, #182C40, #182C40, #101C2C, false);
	gpu_set_blendmode(bm_add);
	draw_rectangle_color(right - 26, 32, right, 576, c_black, #1C6C70, #1C6C70, c_black, false);
	draw_rectangle_color(right, 32, right + 26, 576, #1C6C70, c_black, c_black, #1C6C70, false);
	gpu_set_blendmode(bm_normal);
	draw_set_color(merge_color( #40D8D0, c_white, pulse));
	draw_line_width(right, 32, right, 576, 3);
	draw_set_color(c_white);

	//She slides in quickly and slows down, a few pictures stay behind her while she's fast
	var glide = function(song_time, start) {
		return AVO_BOSS_X + 320 * power(1 - clamp((song_time - start) / 0.9, 0, 1), 3);
	};

	var boss_x = glide(song_time, start);
	var boss_y = 320 + 4 * dsin(clock * 2);
	var size = AVO_BOSS_SCALE * (1 + 0.025 * pulse);
	gpu_set_blendmode(bm_add);
	draw_circle_color(boss_x, AVO_BOSS_Y, 250 + 30 * pulse, merge_color(c_black, #20C8B8, 0.3 + 0.25 * pulse), c_black, false);
	gpu_set_blendmode(bm_normal);

	for (var i = 3; i >= 1; i--) {
		var ghost_x = glide(song_time - 0.05 * i, start);

		if (ghost_x - boss_x > 3) {
			draw_sprite_ext(sprAvoMikuBoss, 0, ghost_x, boss_y, size, size, 0, #60FFF0, 0.4 - 0.1 * i);
		}
	}

	draw_sprite_ext(sprAvoMikuBoss, 0, boss_x, boss_y, size, size, 0, c_white, 1);
}
#endregion

#region 2:30.6 - the end Very fast shapes, then the screen gets white
#macro AVO_ENDING_BAR 81.5625 //7 beats before the last tapped one, frame 7531

function avo_part_ending(timeline) {
	#region Setup
	ending_shapes = array_shuffle([avo_points_circle(14), avo_points_polygon(3, 5), avo_points_polygon(4, 4), avo_points_polygon(5, 3), avo_points_star(5, 2), avo_points_heart(18), avo_points_star(4, 2)]);
	ending_white = 0;

	ending_begin = function() {
		if (!avo_scene(AVO_ENDING_BAR, -1, "tunnel")) {
			return;
		}

		instance_destroy(objAvoCherry);
		avo_flash(4);
		avo_move_player(AVO_INTRO_X, 567);

		avo_draw(AVO_DEPTH_FRONT - 15, -1, function() {
			white = approach(white, objAvoController.ending_white, 0.025);
			draw_set_alpha(white);
			draw_rectangle(-50, -50, room_width + 50, room_height + 50, false);
		}, {white: 0});
	};
	#endregion

	#region The player gets here together with the first shape, 6 more follow on the last tapped beats (frames 7531 - 7566)
	timeline.beats(avo_bar(AVO_ENDING_BAR), AVO_SLOT, 7, function(i) {
		ending_begin();

		var shape_x, shape_y;

		do {
			shape_x = random_range(90, 710);
			shape_y = random_range(70, 270); //Only in the upper half, the player starts at the bottom
		} until (point_distance(shape_x, shape_y, AVO_PLAYER.x, AVO_PLAYER.y) > 220);

		avo_shape_burst(ending_shapes[i], shape_x, shape_y, 24, random(360), random_range(11, 15), 0, {color: avo_rainbow(i), glow: 2});
		avo_shake(6 + i, 10);
	});

	//The shapes are gone by then
	timeline.at(avo_bar(82, 1), function() {
		ending_begin();
		ending_white = 1;
		avo_vanish(objAvoCherry, 30);
		avo_shake(14, 40);
	});

	timeline.at(avo_bar(82, 3), function() {
		ending_begin();

		avo_draw(AVO_DEPTH_FRONT - 30, -1, function() {
			draw_set_alpha(min(clock / 40, 1));
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			draw_set_font(fntTitle);
			draw_set_color(make_color_hsv((clock * 1.5) % 256, 200, 220));
			draw_text(AVO_INTRO_X, 230 + 6 * dsin(clock * 3), "YOU DID IT!");
			draw_set_font(fntMenu);
			draw_set_color(#303040);
			draw_text(AVO_INTRO_X, 320, $"Deaths: {global.deaths}");
			draw_text(AVO_INTRO_X, 375, "Thanks for playing!");
			draw_set_halign(fa_left);
			draw_set_valign(fa_top);
		});
	});
	#endregion
}
#endregion
