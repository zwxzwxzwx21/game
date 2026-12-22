///Things shared by the attacks after 0:37: preparing a part, drawings, beams, cherries in 3D

//Depths for avo_draw
#macro AVO_DEPTH_BACK (layer_get_depth("Player") + 55) //Behind the player
#macro AVO_DEPTH_FRONT 60 //In front of the cherries

#region Parts
///Called at the beginning of every attack like avo_new_part, but it also cleans up after the previous part.
//"jumps" is how many the player has (-1 is infinite), "style" is the background, see objAvoBackground.
//"started_here" is true when the song was started in the middle of this part
function avo_scene(part, jumps, style = "") {
	if (part_now == part) {
		return false;
	}

	started_here = (part_now == 0);
	avo_new_part(part);
	avo_zoom(1);
	cam_follow = 0.1;
	cam_fixed = undefined;
	avo_wobble(0);
	avo_twin(false);
	avo_background(style);
	avo_small_player(false);

	if (mono_side != undefined) {
		avo_mono(undefined);
	}


	with (objAvoScreen) {
		avo_screen_clear_panel();
		instance_destroy();
	}

	layer_set_visible(AVO_BLOCK_LAYER, true);
	instance_destroy(objAvoBox);

	with (objAvoDrawing) {
		if (!keep) {
			instance_destroy();
		}
	}

	instance_destroy(objMovingPlatform);
	avo_remove_scene_blocks();

	AVO_PLAYER.run_speed = 3;
	AVO_PLAYER.jump_total = jumps;

	with (AVO_PLAYER) {
		reset_jumps();
	}

	return true;
}

///Turns the player into a small dot or back
function avo_small_player(on) {
	with (objAvoController) {
		if (small_player == on || dead) {
			return;
		}

		small_player = on;
	}

	global.forms.dotkid = on;

	with (AVO_PLAYER) {
		player_sprite("Fall");
		set_mask();
	}
}

///Removes the blocks made by avo_platform, runs as objAvoController
function avo_remove_scene_blocks() {
	for (var i = 0; i < array_length(scene_blocks); i++) {
		instance_destroy(scene_blocks[i]);
	}

	scene_blocks = [];
}

///A platform that can be jumped through from below, "y" is the top of it. A "solid" one is a normal block
function avo_platform(left, right, y, color = #90C8FF, solid_block = false) {
	var platform;

	if (solid_block) {
		platform = instance_create_layer(left, y, "Blocks", objBlock);
		platform.image_yscale = 12 / platform.sprite_height;
		array_push(objAvoController.scene_blocks, platform);
	} else {
		platform = instance_create_depth(left, y, layer_get_depth(AVO_BLOCK_LAYER) - 10, objMovingPlatform);
	}

	platform.image_xscale = (right - left) / platform.sprite_width;

	//Its own picture is too dark for these backgrounds
	avo_draw(layer_get_depth(AVO_BLOCK_LAYER) - 11, -1, function() {
		if (instance_exists(platform) && (platform.visible || solid_block)) {
			var bottom = platform.bbox_top + 12;
			draw_rectangle_color(platform.bbox_left, platform.bbox_top, platform.bbox_right, bottom, color, color, merge_color(color, c_black, 0.6), merge_color(color, c_black, 0.6), false);
			draw_set_color(c_white);
			draw_line_width(platform.bbox_left, platform.bbox_top, platform.bbox_right, platform.bbox_top, 2);
		}
	}, {platform: platform, color: color, solid_block: solid_block});

	return platform;
}

///Row of cherries on the floor, whoever falls down dies. It comes from "rise" pixels below
function avo_floor(left, right, y, opts = undefined, rise = 60) {
	var cherries = avo_line(left, y + rise, right, y + rise, round((right - left) / 20) + 1, 0, 0, 0, opts ?? {color: #FF4040, glow: 2});

	if (rise > 0) {
		for (var i = 0; i < array_length(cherries); i++) {
			avo_fly_to(cherries[i], cherries[i].x, y, 12);
		}
	}

	return cherries;
}
#endregion

#region Drawings
///Draws something until it's destroyed, or for "steps" steps.
//"draw" and "step" run in every frame as the object itself, they can use "clock" (its age) and everything from "values"
function avo_draw(depth, steps, draw, values = {}, step = undefined) {
	var drawing = instance_create_depth(0, 0, depth, objAvoDrawing);
	var names = struct_get_names(values);

	for (var i = 0; i < array_length(names); i++) {
		drawing[$ names[i]] = values[$ names[i]];
	}

	drawing.life = steps;
	drawing.draw = method(drawing, draw);
	drawing.step = (step != undefined) ? method(drawing, step) : undefined;
	return drawing;
}

///Big shaking text
function avo_text(text, x, y, scale, steps, color = c_white, shake = 4) {
	return avo_draw(AVO_DEPTH_FRONT - 20, steps, function() {
		var pop = 1 + max(1 - clock / 6, 0) * 0.8;
		var text_x = text_x1 + random_range(-shake, shake);
		var text_y = text_y1 + random_range(-shake, shake);
		draw_set_font(fntTitle);
		draw_set_halign(fa_center);
		draw_set_valign(fa_middle);
		draw_set_alpha((life > 0) ? min(life / 8, 1) : 1);

		for (var i = 0; i < 360; i += 45) {
			draw_text_transformed_color(text_x + lengthdir_x(3, i), text_y + lengthdir_y(3, i), text, scale * pop, scale * pop, 0, c_black, c_black, c_black, c_black, draw_get_alpha());
		}

		draw_text_transformed_color(text_x, text_y, text, scale * pop, scale * pop, 0, c_white, c_white, color, color, draw_get_alpha());
		draw_set_halign(fa_left);
		draw_set_valign(fa_top);
	}, {text: text, text_x1: x, text_y1: y, scale: scale, color: color, shake: shake});
}

///Beam that kills. First it's only a thin line for "wait" steps
function avo_beam(x, y, dir, length, wait, steps, color = c_red, width = 8) {
	return avo_draw(AVO_DEPTH_FRONT, wait + steps, function() {
		if (clock < wait) {
			draw_set_alpha(0.5 + 0.4 * clock / wait);
			draw_line_width_color(x1, y1, x2, y2, 3, color, color);
			return;
		}

		var size = width * min(1, life / 5 + 0.2);
		gpu_set_blendmode(bm_add);
		draw_set_alpha(0.35);
		draw_line_width_color(x1, y1, x2, y2, size * 3, color, color);
		gpu_set_blendmode(bm_normal);
		draw_set_alpha(1);
		draw_line_width_color(x1, y1, x2, y2, size, color, color);
		draw_line_width_color(x1, y1, x2, y2, size * 0.45, c_white, c_white);
	}, {x1: x, y1: y, x2: x + lengthdir_x(length, dir), y2: y + lengthdir_y(length, dir), wait: max(wait, 1), color: color, width: width}, function() {
		if (clock < wait || life < 4) {
			return;
		}

		//Both edges and the middle of it
		var side = point_direction(x1, y1, x2, y2) + 90;

		for (var i = -1; i <= 1; i++) {
			var off_x = lengthdir_x(width * 0.4 * i, side);
			var off_y = lengthdir_y(width * 0.4 * i, side);

			if (collision_line(x1 + off_x, y1 + off_y, x2 + off_x, y2 + off_y, AVO_PLAYER, false, false)) {
				kill_player();
				return;
			}
		}
	});
}

///Lightning that always hits the player, for places where nobody is allowed to be.
//The player dies a moment later, otherwise the lightning wouldn't be on the screen that breaks
function avo_strike(color, x = undefined, y = undefined) {
	with (objAvoController) {
		if (dead || instance_exists(strike)) {
			return;
		}

		strike = avo_draw(AVO_DEPTH_FRONT, 24, function() {
			var thick = 18 * min(1, life / 8);
			var last_x = from_x ?? AVO_PLAYER.x;
			var last_y = from_y ?? 0;
			gpu_set_blendmode(bm_add);
			draw_circle_color(AVO_PLAYER.x, AVO_PLAYER.y, 70 * min(1, life / 8), color, c_black, false);
			gpu_set_blendmode(bm_normal);

			//A new zigzag in every frame
			for (var i = 1; i <= 8; i++) {
				var next_x = lerp(from_x ?? AVO_PLAYER.x, AVO_PLAYER.x, i / 8) + ((i < 8) ? random_range(-22, 22) : 0);
				var next_y = lerp(from_y ?? 0, AVO_PLAYER.y, i / 8) + ((i < 8) ? random_range(-8, 8) : 0);
				draw_line_width_color(last_x, last_y, next_x, next_y, thick, color, color);
				draw_line_width_color(last_x, last_y, next_x, next_y, thick * 0.4, c_white, c_white);
				last_x = next_x;
				last_y = next_y;
			}
		}, {color: color, from_x: x, from_y: y}, function() {
			if (clock == 4) {
				kill_player();
			}
		});

		avo_flash(6, color);
	}
}

///Black squares cover the whole room in a random order in the first steps, then they stay, then they go away
function avo_squares(cover, stay, leave) {
	var order = [];

	for (var i = 0; i < 25 * 19; i++) {
		order[i] = i;
	}

	return avo_draw(AVO_DEPTH_FRONT - 10, cover + stay + leave, function() {
		var count = array_length(order);
		var first = (clock > cover + stay) ? ceil((clock - cover - stay) / leave * count) : 0;
		var last = min(ceil(clock / cover * count), count);

		for (var i = first; i < last; i++) {
			var square_x = order[i] % 25 * 32;
			var square_y = order[i] div 25 * 32;
			draw_set_color((i >= last - 12 && clock < cover) ? #303050 : c_black);
			draw_rectangle(square_x, square_y, square_x + 31, square_y + 31, false);
		}
	}, {order: array_shuffle(order), cover: cover, stay: stay, leave: leave});
}
#endregion

#region Cherries in 3D
///Cherries on a shape in 3D, "points" are [x, y, z] from -1 to 1. Call "turn" or "set" of it in every step.
//Only the cherries in front can kill, the ones behind are dark and see-through. With "walls" (for a cube)
//these are all edges of the walls that can be seen from the front
function AvoSolid(points, x, y, size, opts, front, back, walls = false) constructor {
	self.points = points;
	self.x = x;
	self.y = y;
	self.size = size;
	self.front = front; //Colors
	self.back = back;
	self.walls = walls;
	self.yaw = random(360);
	self.pitch = 25;
	self.roll = 0;
	self.safe = true; //Nothing can kill until it's turned off
	cherries = [];

	for (var i = 0; i < array_length(points); i++) {
		cherries[i] = avo_cherry(x, y, 0, 0, opts);
		cherries[i].base_scale = cherries[i].image_xscale;
		cherries[i].deep = 0;
	}

	///Place of a point on the screen and how close it is: [x, y, z]
	static project = function(point) {
		var x1 = point[0] * dcos(yaw) + point[2] * dsin(yaw);
		var z1 = point[2] * dcos(yaw) - point[0] * dsin(yaw);
		var y2 = point[1] * dcos(pitch) - z1 * dsin(pitch);
		var z2 = z1 * dcos(pitch) + point[1] * dsin(pitch);
		var view = size * (1 + z2 * 0.18); //Closer ones are bigger
		return [x + (x1 * dcos(roll) - y2 * dsin(roll)) * view, y + (y2 * dcos(roll) + x1 * dsin(roll)) * view, z2];
	}

	///Can the wall on this side of a cube be seen, for example (0, 1) is the right one
	static sees_wall = function(axis, side) {
		var point = [0, 0, 0];
		point[axis] = side;
		return (project(point)[2] > 0.03);
	}

	///Is a place on the screen inside of a cube
	static contains = function(place_x, place_y) {
		for (var axis = 0; axis < 3; axis++) {
			for (var side = -1; side <= 1; side += 2) {
				if (!sees_wall(axis, side)) {
					continue;
				}

				var corners = [];

				for (var i = 0; i < 4; i++) {
					var point = [0, 0, 0];
					point[axis] = side;
					point[(axis + 1) % 3] = (i == 0 || i == 3) ? -1 : 1;
					point[(axis + 2) % 3] = (i < 2) ? -1 : 1;
					corners[i] = project(point);
				}

				for (var i = 1; i < 3; i++) {
					if (point_in_triangle(place_x, place_y, corners[0][0], corners[0][1], corners[i][0], corners[i][1], corners[i + 1][0], corners[i + 1][1])) {
						return true;
					}
				}
			}
		}

		return false;
	}

	static turn = function(yaw_speed, pitch_speed, roll_speed) {
		set(yaw + yaw_speed, pitch + pitch_speed, roll + roll_speed);
	}

	static set = function(new_yaw, new_pitch, new_roll) {
		yaw = new_yaw;
		pitch = new_pitch;
		roll = new_roll;

		var seen = [];

		if (walls) {
			for (var axis = 0; axis < 3; axis++) {
				seen[axis] = [sees_wall(axis, -1), sees_wall(axis, 1)];
			}
		}

		for (var i = 0; i < array_length(points); i++) {
			var point = points[i];
			var place = project(point);
			var kills = (place[2] > 0);

			if (walls) {
				kills = false;

				for (var axis = 0; axis < 3 && !kills; axis++) {
					kills = (abs(point[axis]) > 0.999 && seen[axis][(point[axis] > 0) ? 1 : 0]);
				}
			}

			with (cherries[i]) {
				x = place[0];
				y = place[1];
				deep = place[2];
				image_xscale = base_scale * (1 + deep * 0.45);
				image_blend = (kills) ? other.front : other.back;
				harmless = (other.safe || !kills);
				dim = (kills) ? 0.5 : 0.25;
				depth = layer_get_depth(AVO_LAYER) - deep;
			}
		}
	}
}

///Points spread evenly on a ball
function avo_points_ball(count) {
	var points = [];

	for (var i = 0; i < count; i++) {
		var height = 1 - 2 * (i + 0.5) / count;
		var radius = sqrt(1 - height * height);
		array_push(points, [radius * dcos(i * 137.508), height, radius * dsin(i * 137.508)]);
	}

	return points;
}

///Points on the 12 edges of a cube, the first 8 are its corners
function avo_points_cube(per_edge) {
	var points = [];
	var corners = [];

	for (var i = 0; i < 8; i++) {
		array_push(corners, [(i & 1) ? 1 : -1, (i & 2) ? 1 : -1, (i & 4) ? 1 : -1]);
	}

	points = array_concat(points, corners);

	for (var i = 0; i < 8; i++) {
		for (var bit = 1; bit <= 4; bit *= 2) {
			if (i & bit) {
				continue;
			}

			var from = corners[i];
			var to = corners[i | bit];

			for (var j = 1; j < per_edge; j++) {
				array_push(points, [lerp(from[0], to[0], j / per_edge), lerp(from[1], to[1], j / per_edge), lerp(from[2], to[2], j / per_edge)]);
			}
		}
	}

	return points;
}
#endregion

#region Groups
///Moves every circling cherry to another middle point
function avo_orbit_move(cherries, x, y) {
	for (var i = 0; i < array_length(cherries); i++) {
		with (cherries[i]) {
			orbit_x = x;
			orbit_y = y;
		}
	}
}

///Changes the distance of circling cherries from their middle point over the given steps
function avo_orbit_radius(cherries, radius, steps) {
	for (var i = 0; i < array_length(cherries); i++) {
		with (cherries[i]) {
			orbit_target = radius;
			orbit_steps = max(steps, 1);
		}
	}
}

///All circling cherries stop circling and fly outwards, each one with a random speed between both
function avo_orbit_release(cherries, speed_min, speed_max, opts = undefined) {
	for (var i = 0; i < array_length(cherries); i++) {
		with (cherries[i]) {
			if (orbiting) {
				orbiting = false;
				direction = orbit_angle;
				speed = random_range(speed_min, speed_max);

				if (opts != undefined) {
					avo_cherry_options(opts);
				}
			}
		}
	}
}

///Random cherry color that is always bright
function avo_random_color() {
	return make_color_hsv(random(256), 200, 255);
}
#endregion
