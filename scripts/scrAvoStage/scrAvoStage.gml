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

///A platform that can be jumped through from below, "y" is the top of it
function avo_platform(left, right, y, color = #90C8FF) {
	var platform = instance_create_depth(left, y, layer_get_depth(AVO_BLOCK_LAYER) - 10, objMovingPlatform);
	platform.image_xscale = (right - left) / platform.sprite_width;

	//Its own picture is too dark for these backgrounds
	avo_draw(platform.depth - 1, -1, function() {
		if (instance_exists(platform) && platform.visible) {
			var bottom = platform.bbox_top + 12;
			draw_rectangle_color(platform.bbox_left, platform.bbox_top, platform.bbox_right, bottom, color, color, merge_color(color, c_black, 0.6), merge_color(color, c_black, 0.6), false);
			draw_set_color(c_white);
			draw_line_width(platform.bbox_left, platform.bbox_top, platform.bbox_right, platform.bbox_top, 2);
		}
	}, {platform: platform, color: color});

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
#macro AVO_SOLID_DEPTH 13 //A cherry can only kill when it's this close to the player's depth, in pixels

///Cherries on a shape in 3D, "points" are [x, y, z] from -1 to 1.
//Only the ones that are exactly as deep as the player can kill, the rest is see-through.
//Call "turn" of it in every step
function AvoSolid(points, x, y, size, opts) constructor {
	self.points = points;
	self.x = x;
	self.y = y;
	self.size = size;
	self.yaw = random(360);
	self.pitch = 25;
	self.roll = 0;
	self.safe = false; //Doesn't kill at all
	cherries = [];

	for (var i = 0; i < array_length(points); i++) {
		cherries[i] = avo_cherry(x, y, 0, 0, opts);
		cherries[i].base_scale = cherries[i].image_xscale;
		cherries[i].deep = 0;
	}

	static turn = function(yaw_speed, pitch_speed, roll_speed) {
		yaw += yaw_speed;
		pitch += pitch_speed;
		roll += roll_speed;

		var sin_yaw = dsin(yaw);
		var cos_yaw = dcos(yaw);
		var sin_pitch = dsin(pitch);
		var cos_pitch = dcos(pitch);
		var sin_roll = dsin(roll);
		var cos_roll = dcos(roll);

		for (var i = 0; i < array_length(points); i++) {
			var point = points[i];
			var x1 = point[0] * cos_yaw + point[2] * sin_yaw;
			var z1 = point[2] * cos_yaw - point[0] * sin_yaw;
			var y2 = point[1] * cos_pitch - z1 * sin_pitch;
			var z2 = z1 * cos_pitch + point[1] * sin_pitch;
			var x3 = x1 * cos_roll - y2 * sin_roll;
			var y3 = y2 * cos_roll + x1 * sin_roll;

			with (cherries[i]) {
				var view = 1 + z2 * 0.18; //Closer ones are bigger
				x = other.x + x3 * other.size * view;
				y = other.y + y3 * other.size * view;
				deep = z2;
				image_xscale = base_scale * (1 + z2 * 0.45);
				harmless = (other.safe || abs(z2 * other.size) > AVO_SOLID_DEPTH);
				dim = 0.28 + 0.2 * (z2 + 1);
				depth = layer_get_depth(AVO_LAYER) - z2;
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
