///Effect of a death in the avoidance, see objAvoDeath

#macro AVO_DEATH_BREAK 15 //Steps until the screen breaks

///Starts the effect, called when the player dies. Behind the broken glass the same attack goes on until a restart
function avo_death() {
	if (!instance_exists(objAvoController) || instance_exists(objAvoDeath)) {
		return;
	}

	instance_create_depth(0, 0, -10000, objAvoDeath);

	with (objAvoTwin) {
		instance_create_layer(x, y, "Player", objBloodEmitter);
		instance_destroy();
	}

	with (objAvoController) {
		dead = true;

		var index = avo_attack_index(time);

		//Who was outside of the circle of the first attack stays in it
		if (index >= 1 && index <= 3 && !three_on) {
			index = 0;
		}

		dead_attack = index + 1;
		dead_hit = avo_half_beats(time);
		loop_from = max(avo_bar(global.avo_attacks[index][0]), 0);
		loop_to = (index + 1 < array_length(global.avo_attacks)) ? avo_bar(global.avo_attacks[index + 1][0]) : avo_bar(82.9);
		dead_progress = clamp((time - loop_from) / (loop_to - loop_from), 0, 1);

		//The attacks need somebody to aim at. The ghost flies around the place where the player died,
		//or where the attack moved it to
		global.avo_player = avo_draw(0, -1, function() {}, {
			x: target_x, y: target_y, home_x: target_x, home_y: target_y, xprevious: target_x, yprevious: target_y, xsafe: target_x, ysafe: target_y,
			hspd: 0, vspd: 0, xscale: 1, run_speed: 3, jump_total: -1, jump_left: 0, keep: true
		}, function() {
			xprevious = x;
			yprevious = y;
			x = lerp(x, home_x + 45 * dsin(clock * 1.7), 0.1);
			y = lerp(y, home_y + 35 * dsin(clock * 2.3), 0.1);
			hspd = x - xprevious;
			vspd = y - yprevious;
			xscale = (hspd < 0) ? -1 : 1;
		});
	}
}

///How many half beats of the song are over
function avo_half_beats(time) {
	return floor((time - AVO_FIRST_BEAT) / (AVO_BEAT / 2) + 0.01);
}

///Goes back in time without changing anything that already exists, so the attack just goes on
function avo_dead_rewind(beats) {
	time -= beats * AVO_BEAT;
	cam_start -= beats * AVO_BEAT;
	dead_hit -= beats * 2;
	timeline.seek(time);
}

///Runs in every step after a death instead of the timeline. Attacks 1 to 12 go on without an end,
//the rest of them starts again when it's over
function avo_dead_step() {
	dead_clock++;

	var half = avo_half_beats(time);
	var hit = (half != dead_hit);
	dead_hit = half;

	if (hit) {
		dead_count++;

		//Now and then a wave changes the color of everything
		if (dead_attack <= 12 && dead_count % 14 == 0) {
			with (objAvoDeath) {
				wave = 0;
				tint++;
			}
		}
	}

	switch (dead_attack) {
		case 1:
			//The circle still finishes what it started, then there are only shapes
			if (time < loop_to - 0.02) {
				timeline.update(time);
			} else {
				intro_dead(hit);
			}
			break;

		case 2:
		case 3:
		case 4:
		case 5:
			//Some beats of the attack again and again. Not its first one, that one prepares it
			if (time >= loop_to - 0.02) {
				avo_dead_rewind(3);
			}

			if (dead_attack == 4) {
				small_dead();
			} else if (dead_attack == 5) {
				//The camera stays at the platform
				AVO_PLAYER.home_x = AVO_INTRO_X;
				AVO_PLAYER.home_y = AVO_SMALL_Y;
			}

			timeline.update(time);
			break;

		case 7:
			if (time >= avo_bar(12)) {
				avo_dead_rewind(8);
			}

			timeline.update(time);
			break;

		case 11:
			if (time >= loop_to - 0.02) {
				avo_dead_rewind(4);
			}

			timeline.update(time);
			break;

		case 6: verse_dead(hit); break;
		case 8: rect_dead(hit); break;
		case 9: numbers_dead(); break;
		case 10: colors_dead(hit); break;
		case 12: mono_dead(hit); break;

		default:
			if (time >= loop_to - 0.02) {
				avo_loop_attack();
			} else {
				timeline.update(time);
			}
	}
}

///Starts the attack from the beginning like in a new try, only for after a death. Runs as objAvoController
function avo_loop_attack() {
	for (var i = 0; i < array_length(arcade_walls); i++) {
		instance_destroy(arcade_walls[i]);
	}

	with (objAvoScreen) {
		avo_screen_clear_panel();
		instance_destroy();
	}

	with (objAvoDrawing) {
		if (!keep) {
			instance_destroy();
		}
	}

	instance_destroy(objAvoCherry);
	instance_destroy(objAvoBox);
	instance_destroy(objAvoSpike);
	instance_destroy(objAvoBackground);
	instance_destroy(objMovingPlatform);
	avo_remove_scene_blocks();
	cam_fixed = undefined;
	layer_set_visible(AVO_BLOCK_LAYER, true);

	if (room_empty) {
		avo_restore_platforms();
	}

	mono_side = undefined;
	part_now = 0;
	avo_zoom(1);
	avo_wobble(0);

	//Building it again also prepares everything that the attacks remember
	time = loop_from - 1 / AVO_FPS;
	timeline = new AvoTimeline(id);
	avo_build_timeline(timeline);
	timeline.seek(time + 0.001);
	drawn = false;

	//Another wave with another color
	with (objAvoDeath) {
		wave = 0;
		tint++;
	}
}

///Cuts the screen into pieces, smaller ones are closer to the given point (from 0 to 1)
function avo_death_shards(center_x, center_y) {
	var width = room_width;
	var height = room_height;
	var start_x = center_x * width;
	var start_y = center_y * height;

	//Cracks go from the point to all 4 corners, with more of them in between
	var dirs = [];
	var corners = [[width, 0], [0, 0], [0, height], [width, height]];

	for (var i = 0; i < 4; i++) {
		var dir = point_direction(start_x, start_y, corners[i][0], corners[i][1]);
		var next = corners[(i + 1) % 4];
		var turn = (point_direction(start_x, start_y, next[0], next[1]) - dir + 360) % 360;
		var count = max(round(turn / 22), 2);

		for (var j = 0; j < count; j++) {
			array_push(dirs, dir + turn * (j + ((j == 0) ? 0 : random_range(-0.3, 0.3))) / count);
		}
	}

	//Points on every crack, the last one is on the edge of the screen
	var lines = [];

	for (var i = 0; i < array_length(dirs); i++) {
		var step_x = dcos(dirs[i]);
		var step_y = -dsin(dirs[i]);
		var len_x = (abs(step_x) < 0.0001) ? infinity : (((step_x > 0) ? width : 0) - start_x) / step_x;
		var len_y = (abs(step_y) < 0.0001) ? infinity : (((step_y > 0) ? height : 0) - start_y) / step_y;
		var len = min(len_x, len_y);
		var parts = [random_range(0.08, 0.14), random_range(0.24, 0.36), random_range(0.5, 0.72), 1];
		var line = [];

		for (var j = 0; j < 4; j++) {
			array_push(line, [start_x + step_x * len * parts[j], start_y + step_y * len * parts[j]]);
		}

		array_push(lines, line);
	}

	//The pieces are between two neighboring cracks
	var shards = [];

	for (var i = 0; i < array_length(lines); i++) {
		var line1 = lines[i];
		var line2 = lines[(i + 1) % array_length(lines)];
		array_push(shards, avo_death_shard([[start_x, start_y], line1[0], line2[0]], start_x, start_y));

		for (var j = 0; j < 3; j++) {
			if (choose(true, false)) {
				array_push(shards, avo_death_shard([line1[j], line1[j + 1], line2[j + 1], line2[j]], start_x, start_y));
			} else {
				array_push(shards, avo_death_shard([line1[j], line1[j + 1], line2[j + 1]], start_x, start_y));
				array_push(shards, avo_death_shard([line1[j], line2[j + 1], line2[j]], start_x, start_y));
			}
		}
	}

	return shards;
}

///One piece of the screen, "corners" are its places on the screen
function avo_death_shard(corners, start_x, start_y) {
	var count = array_length(corners);
	var mid_x = 0;
	var mid_y = 0;

	for (var i = 0; i < count; i++) {
		mid_x += corners[i][0] / count;
		mid_y += corners[i][1] / count;
	}

	//[place from the middle of the piece, place on the picture from 0 to 1]
	var points = [];

	for (var i = 0; i < count; i++) {
		array_push(points, [corners[i][0] - mid_x, corners[i][1] - mid_y, corners[i][0] / room_width, corners[i][1] / room_height]);
	}

	var dist = point_distance(start_x, start_y, mid_x, mid_y);
	var dir = point_direction(start_x, start_y, mid_x, mid_y) + random_range(-15, 15);
	var spd = random_range(0.6, 1.4) * max(9 - dist / 70, 1.5);

	return {
		points: points,
		x: mid_x,
		y: mid_y,
		hspd: lengthdir_x(spd, dir),
		vspd: lengthdir_y(spd, dir) - 1,
		wait: floor(dist / 45) + irandom(4), //The furthest ones hold on a bit longer
		angle: 0,
		spin: random_range(-4, 4),
		flip: 0,
		flip_spin: random_range(3, 9) * choose(-1, 1),
		scale: 1,
		grow: random_range(-0.004, 0.012)
	};
}

///Current place of a corner of a piece, it turns around like in 3D
function avo_death_corner(shard, index) {
	static result = [0, 0];
	var point = shard.points[index];
	var corner_x = point[0] * dcos(shard.flip) * shard.scale;
	var corner_y = point[1] * shard.scale;
	result[0] = shard.x + corner_x * dcos(shard.angle) + corner_y * dsin(shard.angle);
	result[1] = shard.y - corner_x * dsin(shard.angle) + corner_y * dcos(shard.angle);
	return result;
}

function avo_death_draw_shard(shard, texture) {
	var light = 110 + 145 * abs(dcos(shard.flip));
	var color = make_color_rgb(light, light, light);
	draw_primitive_begin_texture(pr_trianglefan, texture);

	for (var i = 0; i < array_length(shard.points); i++) {
		var corner = avo_death_corner(shard, i);
		draw_vertex_texture_color(corner[0], corner[1], shard.points[i][2], shard.points[i][3], color, 1);
	}

	draw_primitive_end();
}

function avo_death_draw_edges(shard) {
	var color = merge_color(#203048, #B0D8FF, power(abs(dsin(shard.flip)), 3));
	draw_primitive_begin(pr_linestrip);

	for (var i = 0; i <= array_length(shard.points); i++) {
		var corner = avo_death_corner(shard, i % array_length(shard.points));
		draw_vertex_color(corner[0], corner[1], color, 1);
	}

	draw_primitive_end();
}

///Turns the shader on, called by objAvoDeath. The values are explained in shdAvoDeath
function avo_death_shader(radius, push, split, invert, grey) {
	shader_set(shdAvoDeath);
	shader_set_uniform_f(uniforms.u_center, center_x, center_y);
	shader_set_uniform_f(uniforms.u_aspect, room_width / room_height);
	shader_set_uniform_f(uniforms.u_radius, radius);
	shader_set_uniform_f(uniforms.u_push, push);
	shader_set_uniform_f(uniforms.u_split, split);
	shader_set_uniform_f(uniforms.u_invert, invert);
	shader_set_uniform_f(uniforms.u_grey, grey);

	//The new color is inside of the wave and the last one outside
	static tints = [[0.75, 0.66, 0.95], [0.5, 0.92, 0.95], [1, 0.58, 0.78], [0.62, 0.95, 0.62], [1, 0.8, 0.5]];
	var new_tint = tints[tint % 5];
	var old_tint = tints[max(tint - 1, 0) % 5];
	shader_set_uniform_f(uniforms.u_tint, new_tint[0], new_tint[1], new_tint[2]);
	shader_set_uniform_f(uniforms.u_tint_old, old_tint[0], old_tint[1], old_tint[2]);
}
