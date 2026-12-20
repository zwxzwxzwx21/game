///Other versions of attack 13 (bar 20) to try out. N and B switch between them and play only this attack
//again and again, F11 goes back to the whole song and keeps the chosen version, see scrAvoDebug.
//The rhythm of the attack: 9 sixteenths from beat 0 to beat 2, then eighths on 2.5, 3 and 3.5, attack 14 starts on beat 4

#macro AVO_V13 global.avo_v13
global.avo_v13 = 0; //0 is the player traces in scrAvoDrop
global.avo_lab = false; //Only attack 13 is played, again and again
global.avo_v13_names = ["player traces", "corner fans", "lasers", "pinball", "upside down", "spiral", "cage", "shape bombs", "teleport", "mirror", "windmill"];
#macro AVO_V13_COUNT array_length(global.avo_v13_names)
#macro AVO_LAB_FROM avo_bar(19, 2) //Where the song starts when only attack 13 is played, 2 beats before it
#macro AVO_LAB_COLORS global.avo_lab_colors
global.avo_lab_colors = [ #40E0FF, #FF50E0, #FFA030]; //One for every eighth

///Plays the chosen version again after it ends, called by objAvoDebug
function avo_lab_step() {
	if (global.avo_lab && instance_exists(objAvoController) && objAvoController.time > avo_bar(21, 1)) {
		global.avo_start_time = AVO_LAB_FROM;
		return true;
	}

	return false;
}

function avo_part_lab(timeline) {
	#region Setup
	lab_list = []; //What the version needs to remember: cherries, places...
	lab_angle = 0;
	lab_goal = 0;
	lab_turn = 1;
	lab_hole = 0;

	//True only the first time, then the version prepares its things
	lab_begin = function(jumps = -1) {
		if (!avo_scene(20, jumps, "stars")) {
			return false;
		}

		avo_flash(14);
		avo_evaporate();
		lab_list = [];

		if (started_here) {
			avo_move_player(AVO_INTRO_X, AVO_INTRO_Y);
		}

		return true;
	};

	//Every eighth: 0, 1, 2
	lab_eighths = function(timeline, func) {
		timeline.beats(avo_bar(20, 2.5), AVO_BEAT / 2, 3, func);
	};

	lab_sixteenths = function(timeline, func) {
		timeline.beats(avo_bar(20), AVO_SLOT, 9, func);
	};
	#endregion

	switch (AVO_V13) {
		#region 1: Corner fans. Fans from the corners at the player, rings from the middle on the eighths
		case 1:
			lab_sixteenths(timeline, function(i) {
				lab_begin();
				var corners = [[48, 48], [752, 48], [752, 560], [48, 560]];
				var corner = corners[i % 4];
				avo_fan(corner[0], corner[1], 3, avo_aim(corner[0], corner[1]), 26, 6.5, {color: avo_rainbow(i), scale: 0.75, glow: 2});
			});

			lab_eighths(timeline, function(i) {
				lab_begin();
				avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 18 + 6 * i, 10, random(360), 3.6, 0, {color: c_white, scale: 0.8, glow: 2, fade: 3});
			});
			break;
		#endregion

		#region 2: Lasers. Every sixteenth a line goes through the player, they shoot in threes on the eighths and leave cherries
		case 2:
			lab_sixteenths(timeline, function(i) {
				lab_begin();
				var group = min(i div 3, 2);
				var place = avo_target();
				var dir = random(180);
				var wait = round((avo_bar(20, 2.5 + 0.5 * group) - time) * AVO_FPS);
				avo_beam(place.x - lengthdir_x(1000, dir), place.y - lengthdir_y(1000, dir), dir, 2000, wait, 9, AVO_LAB_COLORS[group], 10);
				array_push(lab_list, {x: place.x, y: place.y, dir: dir, group: group});
			});

			//Cherries go away from both sides of the line
			lab_eighths(timeline, function(i) {
				lab_begin();

				for (var j = 0; j < array_length(lab_list); j++) {
					var line = lab_list[j];

					if (line.group == i) {
						for (var k = -14; k <= 14; k++) {
							var spot_x = line.x + lengthdir_x(k * 60, line.dir);
							var spot_y = line.y + lengthdir_y(k * 60, line.dir);

							if (spot_x > 0 && spot_x < room_width && spot_y > 0 && spot_y < room_height) {
								avo_cherry(spot_x, spot_y, line.dir + 90, 2.2, {color: AVO_LAB_COLORS[i], scale: 0.6, glow: 1.5, fade: 4});
								avo_cherry(spot_x, spot_y, line.dir - 90, 2.2, {color: AVO_LAB_COLORS[i], scale: 0.6, glow: 1.5, fade: 4});
							}
						}
					}
				}
			});
			break;
		#endregion

		#region 3: Pinball. Cherries bounce around the room, on every eighth a third of them turns at the player
		case 3:
			lab_sixteenths(timeline, function(i) {
				lab_begin();

				repeat (2) {
					array_push(lab_list, avo_cherry(AVO_INTRO_X, AVO_INTRO_Y, random(360), random_range(4, 6), {color: avo_rainbow(i), scale: 0.8, glow: 2, bounces: 4, fade: 6}));
				}
			});

			lab_eighths(timeline, function(i) {
				lab_begin();

				for (var j = i; j < array_length(lab_list); j += 3) {
					with (lab_list[j]) {
						direction = avo_aim(x, y);
						speed = 6;
						image_blend = c_white;
						avo_cherry_options({glow: 2.5});
					}
				}
			});
			break;
		#endregion

		#region 4: Upside down. Cherries fall on the player, on every eighth the gravity turns over, for the player too
		case 4:
			lab_sixteenths(timeline, function(i) {
				lab_begin(2);
				var down = (global.grav > 0) ? 270 : 90;

				repeat (2) {
					var drop_x = clamp(AVO_PLAYER.x + random_range(-170, 170), 50, 750);
					var drop_y = (down == 270) ? 40 : 568;
					array_push(lab_list, avo_cherry(drop_x, drop_y, down, 1.5, {color: avo_rainbow(i + 3), scale: 0.75, glow: 2, grav: 0.3, grav_dir: down, life: 150}));
				}
			});

			lab_eighths(timeline, function(i) {
				lab_begin(2);

				if (!dead) {
					flip_grav();
				}

				avo_flash(4);

				for (var j = 0; j < array_length(lab_list); j++) {
					with (lab_list[j]) {
						gravity_direction += 180;
					}
				}
			});

			//Normal again for attack 14
			timeline.at(avo_bar(21) - 0.02, function() {
				if (global.grav < 0) {
					if (!dead) {
						flip_grav(1);
					} else {
						global.grav = 1;
					}
				}
			});
			break;
		#endregion

		#region 5: Spiral from the middle, on the eighths rings that turn the other way
		case 5:
			lab_sixteenths(timeline, function(i) {
				lab_begin();
				avo_spiral(AVO_INTRO_X, AVO_INTRO_Y, 6, i, 17, 4.2, {color: avo_rainbow_smooth(i * 0.7), scale: 0.75, glow: 2, fade: 4});
			});

			lab_eighths(timeline, function(i) {
				lab_begin();
				avo_ring(AVO_INTRO_X, AVO_INTRO_Y, 24, 10, random(360), 3.5, 0, {color: c_white, scale: 0.8, glow: 2, fade: 4, curve: (i % 2 == 0) ? -1.3 : 1.3});
			});
			break;
		#endregion

		#region 6: Cage. Lines with a hole come from the sides and stop, on the eighths they go on through the room
		case 6:
			lab_sixteenths(timeline, function(i) {
				lab_begin();
				var side = i % 4; //Left, top, right, bottom
				var dirs = [0, 270, 180, 90];
				var dir = dirs[side];
				var length = (side % 2 == 0) ? room_height : room_width;
				var hole = random_range(110, length - 110);
				var cherries = [];

				for (var pos = 20; pos < length - 10; pos += 26) {
					if (abs(pos - hole) > 45) {
						var start_x = (side == 0) ? 0 : ((side == 2) ? room_width : pos);
						var start_y = (side == 1) ? 0 : ((side == 3) ? room_height : pos);
						array_push(cherries, avo_cherry(start_x, start_y, dir, 8, {color: avo_rainbow(i), scale: 0.75, glow: 2, travel: 9 + 5 * (i div 4)}));
					}
				}

				array_push(lab_list, cherries);
			});

			lab_eighths(timeline, function(i) {
				lab_begin();

				for (var j = 3 * i; j < min(3 * i + 3, array_length(lab_list)); j++) {
					for (var k = 0; k < array_length(lab_list[j]); k++) {
						with (lab_list[j][k]) {
							speed = 4.5;
						}
					}
				}
			});
			break;
		#endregion

		#region 7: Shape bombs. See-through shapes appear around the player, on the eighths they blow up in threes
		case 7:
			lab_sixteenths(timeline, function(i) {
				lab_begin();
				var shapes = [avo_points_polygon(3, 4), avo_points_polygon(4, 3), avo_points_star(5, 2), avo_points_circle(12)];
				var points = shapes[i % 4];
				var group = min(i div 3, 2);
				var place_x, place_y;

				do {
					place_x = random_range(120, 680);
					place_y = random_range(120, 490);
				} until (point_distance(place_x, place_y, AVO_PLAYER.x, AVO_PLAYER.y) > 110);

				var angle = random(360);
				var cherries = avo_shape(points, place_x, place_y, 38, angle, 0, 0, {color: AVO_LAB_COLORS[group], scale: 0.7, harmless: true, dim: 0.4});
				array_push(lab_list, {x: place_x, y: place_y, points: points, angle: angle, group: group, cherries: cherries});
			});

			lab_eighths(timeline, function(i) {
				lab_begin();

				for (var j = 0; j < array_length(lab_list); j++) {
					var bomb = lab_list[j];

					if (bomb.group == i) {
						for (var k = 0; k < array_length(bomb.cherries); k++) {
							instance_destroy(bomb.cherries[k]);
						}

						avo_shape_burst(bomb.points, bomb.x, bomb.y, 38, bomb.angle, 4, 0, {color: AVO_LAB_COLORS[i], scale: 0.75, glow: 2});
					}
				}
			});
			break;
		#endregion

		#region 8: Teleport. On the eighths the player jumps to the marked places and where it was a ring blows up
		case 8:
			lab_sixteenths(timeline, function(i) {
				if (lab_begin()) {
					var last_x = AVO_PLAYER.x;
					var last_y = AVO_PLAYER.y;

					for (var j = 0; j < 3; j++) {
						var spot_x, spot_y;

						do {
							spot_x = random_range(100, 700);
							spot_y = random_range(100, 500);
						} until (point_distance(spot_x, spot_y, last_x, last_y) > 220);

						array_push(lab_list, [spot_x, spot_y]);
						last_x = spot_x;
						last_y = spot_y;
					}

					//The places with their numbers, the next one is bright
					avo_draw(AVO_DEPTH_BACK, -1, function() {
						var spots = objAvoController.lab_list;
						var next = clamp(floor((objAvoController.time - avo_bar(20, 2.5)) / (AVO_BEAT / 2)) + 1, 0, 3);
						draw_set_circle_precision(32);
						draw_set_halign(fa_center);
						draw_set_valign(fa_middle);
						draw_set_font(fntMenu3);

						for (var j = next; j < array_length(spots); j++) {
							draw_set_alpha((j == next) ? 0.9 : 0.35);
							draw_set_color(AVO_LAB_COLORS[j]);
							draw_circle(spots[j][0], spots[j][1], 18, true);
							draw_circle(spots[j][0], spots[j][1], 19, true);
							draw_text(spots[j][0], spots[j][1], string(j + 1));
						}

						draw_set_alpha(1);
						draw_set_color(c_white);
						draw_set_halign(fa_left);
						draw_set_valign(fa_top);
					});
				}

				//From the top and the bottom at the player
				var from_x = random_range(60, 740);
				var from_y = (i % 2 == 0) ? 40 : 568;
				avo_cherry(from_x, from_y, avo_aim(from_x, from_y), 6, {color: avo_rainbow(i), scale: 0.75, glow: 2});
			});

			lab_eighths(timeline, function(i) {
				lab_begin();

				if (array_length(lab_list) > i) {
					var old = avo_target();

					if (!dead) {
						avo_move_player(lab_list[i][0], lab_list[i][1]);
					}

					avo_ring(old.x, old.y, 16, 4, random(360), 3.5, 0, {color: AVO_LAB_COLORS[i], scale: 0.8, glow: 2});
					avo_flash(4);
				}
			});
			break;
		#endregion

		#region 9: Mirror. A red copy of the player on the other side of the room shoots at it
		case 9:
			lab_sixteenths(timeline, function(i) {
				if (lab_begin()) {
					avo_draw(AVO_DEPTH_BACK, -1, function() {
						if (!objAvoController.dead && instance_exists(AVO_PLAYER)) {
							var mirror_x = room_width - AVO_PLAYER.x;
							var mirror_y = room_height - AVO_PLAYER.y;
							gpu_set_blendmode(bm_add);
							draw_circle_color(mirror_x, mirror_y, 30, #802030, c_black, false);
							gpu_set_blendmode(bm_normal);
							draw_sprite_ext(AVO_PLAYER.sprite_index, AVO_PLAYER.image_index, mirror_x, mirror_y, -AVO_PLAYER.xscale, -AVO_PLAYER.image_yscale, 0, #FF6070, 0.9);
						}
					});
				}

				var mirror_x = room_width - AVO_PLAYER.x;
				var mirror_y = room_height - AVO_PLAYER.y;
				avo_cherry(mirror_x, mirror_y, avo_aim(mirror_x, mirror_y), 6.5, {color: #FF5070, scale: 0.75, glow: 2, fade: 3});
			});

			lab_eighths(timeline, function(i) {
				lab_begin();
				avo_ring(room_width - AVO_PLAYER.x, room_height - AVO_PLAYER.y, 14, 8, random(360), 3.8, 0, {color: c_white, scale: 0.8, glow: 2, fade: 3});
			});
			break;
		#endregion

		#region 10: Windmill. 4 long arms jump forward on every sixteenth, they have a hole that moves out on the eighths
		case 10:
			lab_sixteenths(timeline, function(i) {
				if (lab_begin()) {
					lab_angle = 45;
					lab_goal = 45;
					lab_turn = 1;
					lab_hole = 110;

					for (var arm = 0; arm < 4; arm++) {
						for (var dist = 24; dist < 520; dist += 22) {
							var cherry = avo_cherry(AVO_INTRO_X, AVO_INTRO_Y, 0, 0, {color: avo_rainbow(arm * 2), scale: 0.75, glow: 1.5, fade: 12, area: [-600, -600, 1400, 1200]});
							array_push(lab_list, {cherry: cherry, arm: arm, dist: dist});
						}
					}
				}

				lab_goal += 22.5 * lab_turn;
			});

			lab_eighths(timeline, function(i) {
				lab_begin();
				lab_turn = -lab_turn;
				lab_goal += 22.5 * lab_turn;
				lab_hole += 70;
			});

			timeline.during(avo_bar(20), avo_bar(21) - 0.03, function() {
				lab_angle = lerp(lab_angle, lab_goal, 0.4);

				for (var j = 0; j < array_length(lab_list); j++) {
					var part = lab_list[j];

					with (part.cherry) {
						var dir = other.lab_angle + 90 * part.arm;
						x = AVO_INTRO_X + lengthdir_x(part.dist, dir);
						y = AVO_INTRO_Y + lengthdir_y(part.dist, dir);
						harmless = (abs(part.dist - other.lab_hole) < 34);
						dim = 0.15;
					}
				}
			});

			//The arms fly apart when attack 14 starts
			timeline.at(avo_bar(21) - 0.03, function() {
				for (var j = 0; j < array_length(lab_list); j++) {
					var part = lab_list[j];

					with (part.cherry) {
						direction = other.lab_angle + 90 * part.arm;
						speed = 2 + part.dist / 70;
						harmless = false;
						area = [0, 0, room_width, room_height];
					}
				}
			});
			break;
		#endregion
	}
}
