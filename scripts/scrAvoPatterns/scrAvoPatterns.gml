///Ready-made patterns of cherries
//
//Every pattern returns an array with its cherries, so they can be changed later.
//"opts" is the same as in avo_cherry.

#region Target
///Position of the player, or the last known one if the player is dead
function avo_target() {
	if (instance_exists(objPlayer)) {
		return {x: objPlayer.x, y: objPlayer.y};
	}

	return {x: objAvoController.target_x, y: objAvoController.target_y};
}

///Direction from a point to the player
function avo_aim(x, y) {
	var target = avo_target();
	return point_direction(x, y, target.x, target.y);
}

///The same for a cherry with "curve": it has to start a bit to the side, so the curve ends on the player
function avo_aim_curved(x, y, curve, spd) {
	var target = avo_target();
	var dist = point_distance(x, y, target.x, target.y);
	return avo_aim(x, y) - darcsin(clamp(dist * degtorad(curve) / (2 * spd), -1, 1));
}
#endregion

#region Bursts
///Circle of cherries. "turn" is where they go: 0 = outwards, 180 = inwards, 90 = sideways
function avo_ring(x, y, count, radius, angle, spd, turn = 0, opts = undefined) {
	var cherries = array_create(count);

	for (var i = 0; i < count; i++) {
		var dir = angle + 360 / count * i;
		cherries[i] = avo_cherry(x + lengthdir_x(radius, dir), y + lengthdir_y(radius, dir), dir + turn, spd, opts);
	}

	return cherries;
}

///Cherries from one point spread evenly around a direction
function avo_fan(x, y, count, dir, spread, spd, opts = undefined) {
	var cherries = array_create(count);

	for (var i = 0; i < count; i++) {
		var offset = (count > 1) ? (i / (count - 1) - 0.5) * spread : 0;
		cherries[i] = avo_cherry(x, y, dir + offset, spd, opts);
	}

	return cherries;
}

///Random cherries from one point that fall down because of gravity. Repeat it every few steps
function avo_fountain(x, y, count, dir, spread, spd_min, spd_max, grav, opts = undefined) {
	var cherries = array_create(count);

	for (var i = 0; i < count; i++) {
		cherries[i] = avo_cherry(x, y, dir + random_range(-0.5, 0.5) * spread, random_range(spd_min, spd_max), opts);
		cherries[i].gravity = grav;
	}

	return cherries;
}

///One shot of a spiral. Call it repeatedly with "index" going up by 1
function avo_spiral(x, y, arms, index, angle_step, spd, opts = undefined) {
	return avo_ring(x, y, arms, 0, index * angle_step, spd, 0, opts);
}
#endregion

#region Groups
///Makes cherries circle around a point, "turn" is in degrees per step (below 0 is clockwise)
//With "radius" they also get closer or further, so they are that far from the point after the given steps
function avo_orbit(cherries, x, y, turn, radius = undefined, steps = 1) {
	for (var i = 0; i < array_length(cherries); i++) {
		var cherry = cherries[i];
		cherry.orbiting = true;
		cherry.orbit_x = x;
		cherry.orbit_y = y;
		cherry.orbit_turn = turn;
		cherry.orbit_turn_goal = turn;
		cherry.orbit_angle = point_direction(x, y, cherry.x, cherry.y);
		cherry.orbit_radius = point_distance(x, y, cherry.x, cherry.y);
		cherry.orbit_target = radius ?? cherry.orbit_radius;
		cherry.orbit_steps = steps;
		cherry.speed = 0;
		cherry.gravity = 0;
	}
}

///Circling cherries appear at another distance from their point right away, without flying there
function avo_orbit_teleport(cherries, radius) {
	for (var i = 0; i < array_length(cherries); i++) {
		with (cherries[i]) {
			orbit_radius = radius;
			orbit_target = radius;
			orbit_steps = 0;
			x = orbit_x + lengthdir_x(radius, orbit_angle);
			y = orbit_y + lengthdir_y(radius, orbit_angle);

			//Otherwise the trail would show the way between both places
			avo_reset_trail();
		}
	}
}

///Changes how fast circling cherries turn, they speed up or slow down smoothly
function avo_orbit_turn(cherries, turn) {
	for (var i = 0; i < array_length(cherries); i++) {
		with (cherries[i]) {
			orbit_turn_goal = turn;
		}
	}
}
#endregion

#region Spikes
//Behind the blocks, so the spikes are hidden before they come out
#macro AVO_SPIKE_LAYER "Spikes"

///Spikes that come out of the top of a platform, "x" and "y" are the top left corner of it
function avo_spikes(x, y, count, steps) {
	for (var i = 0; i < count; i++) {
		var spike = instance_create_layer(x + 32 * i, y, AVO_SPIKE_LAYER, objAvoSpike);
		spike.out_speed = 32 / max(steps, 1);
	}
}

///All spikes go back into the platforms
function avo_hide_spikes(steps) {
	with (objAvoSpike) {
		out_target = 0;
		out_speed = 32 / max(steps, 1);
	}
}
#endregion

#region Lines
///Line of cherries between two points, all going in the same direction
//With "wait" above 0 each next cherry starts that many steps later, which makes a wave
function avo_line(x1, y1, x2, y2, count, dir, spd, wait = 0, opts = undefined) {
	var cherries = array_create(count);

	for (var i = 0; i < count; i++) {
		var pos = (count > 1) ? i / (count - 1) : 0.5;
		cherries[i] = avo_cherry(lerp(x1, x2, pos), lerp(y1, y2, pos), dir, spd, opts);

		if (wait > 0 && i > 0) {
			avo_hold(cherries[i], cherries[i].hold + wait * i);
		}
	}

	return cherries;
}
#endregion

#region Shapes
///Draws a shape with cherries, the whole shape moves in one direction
//"points" comes from one of the avo_points functions below, "size" is the radius in pixels
function avo_shape(points, x, y, size, angle, dir, spd, opts = undefined) {
	var count = array_length(points);
	var cherries = array_create(count);

	for (var i = 0; i < count; i++) {
		var len = point_distance(0, 0, points[i][0], points[i][1]) * size;
		var point_dir = point_direction(0, 0, points[i][0], points[i][1]) + angle;
		cherries[i] = avo_cherry(x + lengthdir_x(len, point_dir), y + lengthdir_y(len, point_dir), dir, spd, opts);
	}

	return cherries;
}

///Like avo_shape, but the shape grows outwards from its middle. "spd" is the speed of its furthest points
//Closer to the middle than "safe" pixels the cherries are see-through and can't kill
function avo_shape_burst(points, x, y, size, angle, spd, safe = 0, opts = undefined) {
	var count = array_length(points);
	var cherries = array_create(count);

	for (var i = 0; i < count; i++) {
		var len = point_distance(0, 0, points[i][0], points[i][1]);
		var dir = point_direction(0, 0, points[i][0], points[i][1]) + angle;
		cherries[i] = avo_cherry(x + lengthdir_x(len * size, dir), y + lengthdir_y(len * size, dir), dir, spd * len, opts);

		if (safe > len * size) {
			cherries[i].safe_x = x;
			cherries[i].safe_y = y;
			cherries[i].safe_radius = safe;
			cherries[i].image_alpha = 0;
		}
	}

	return cherries;
}

///Points between the given corners, "per_side" cherries on each side
//It can also be an array like [3, 2] when the sides should have different amounts
function avo_points_path(corners, per_side) {
	var points = [];
	var count = array_length(corners);

	for (var i = 0; i < count; i++) {
		var from = corners[i];
		var to = corners[(i + 1) % count];
		var amount = is_array(per_side) ? per_side[i % array_length(per_side)] : per_side;

		for (var j = 0; j < amount; j++) {
			array_push(points, [lerp(from[0], to[0], j / amount), lerp(from[1], to[1], j / amount)]);
		}
	}

	return points;
}

///Triangle (3), square (4), pentagon (5)...
function avo_points_polygon(sides, per_side) {
	var corners = [];

	for (var i = 0; i < sides; i++) {
		var dir = 90 + 360 / sides * (i + ((sides % 2 == 0) ? 0.5 : 0));
		array_push(corners, [lengthdir_x(1, dir), lengthdir_y(1, dir)]);
	}

	return avo_points_path(corners, per_side);
}

///Makes the points of a shape smaller or bigger, with array_concat shapes can be put inside of each other
function avo_points_scale(points, scale) {
	var result = [];

	for (var i = 0; i < array_length(points); i++) {
		result[i] = [points[i][0] * scale, points[i][1] * scale];
	}

	return result;
}

///"ratio" is the height compared to the width, 608 / 800 has the shape of the screen
function avo_points_rect(ratio, per_side) {
	return avo_points_path([[-1, -ratio], [1, -ratio], [1, ratio], [-1, ratio]], per_side);
}

function avo_points_circle(count) {
	return avo_points_polygon(count, 1);
}

///"inner" is how deep the star is cut, 0.4 looks like a normal star
function avo_points_star(tips, per_side, inner = 0.4) {
	var corners = [];

	for (var i = 0; i < tips * 2; i++) {
		var dir = 90 + 180 / tips * i;
		var len = (i % 2 == 0) ? 1 : inner;
		array_push(corners, [lengthdir_x(len, dir), lengthdir_y(len, dir)]);
	}

	return avo_points_path(corners, per_side);
}

function avo_points_heart(count) {
	var points = [];

	for (var i = 0; i < count; i++) {
		var t = 360 / count * i;
		var px = 16 * power(dsin(t), 3);
		var py = 13 * dcos(t) - 5 * dcos(2 * t) - 2 * dcos(3 * t) - dcos(4 * t);
		array_push(points, [px / 17, -py / 17]);
	}

	return points;
}
#endregion

#region Writing
///The closest cherries from "pool" fly to the given places ([x, y]), they leave the pool and are returned
function avo_gather(pool, places, color, steps) {
	var used = [];

	for (var i = 0; i < array_length(places); i++) {
		var goal_x = places[i][0];
		var goal_y = places[i][1];
		var best = -1;
		var best_dist = infinity;

		for (var j = 0; j < array_length(pool); j++) {
			var dist = instance_exists(pool[j]) ? point_distance(pool[j].x, pool[j].y, goal_x, goal_y) : infinity;

			if (dist < best_dist) {
				best = j;
				best_dist = dist;
			}
		}

		if (best == -1) {
			break;
		}

		var cherry = pool[best];
		array_delete(pool, best, 1);
		array_push(used, cherry);
		avo_fly_to(cherry, goal_x, goal_y, steps, true);

		with (cherry) {
			harmless = false;
			image_blend = color;
			image_xscale = 0.75;
			image_yscale = 0.75;
		}
	}

	return used;
}

///Places for avo_gather on the lines of a letter or a digit. "lines" are [x1, y1, x2, y2] from 0 to 1,
//"x" and "y" are the middle of the letter, "gap" is the space between cherries
function avo_places_lines(lines, x, y, width, height, gap) {
	var places = [];

	for (var i = 0; i < array_length(lines); i++) {
		var line = lines[i];
		var count = max(round(point_distance(line[0] * width, line[1] * height, line[2] * width, line[3] * height) / gap), 1);

		for (var j = 0; j <= count; j++) {
			array_push(places, [x + (lerp(line[0], line[2], j / count) - 0.5) * width, y + (lerp(line[1], line[3], j / count) - 0.5) * height]);
		}
	}

	return places;
}

///The same for the outline of these lines, it goes around all of them "space" pixels away
function avo_places_outline(lines, x, y, width, height, gap, space) {
	var path = avo_places_lines(lines, x, y, width, height, 4);
	var places = [];

	//Goes around every point of the lines and leaves only what isn't too close to the other ones
	for (var i = 0; i < array_length(path); i++) {
		for (var dir = 0; dir < 360; dir += 30) {
			var spot_x = path[i][0] + lengthdir_x(space, dir);
			var spot_y = path[i][1] + lengthdir_y(space, dir);
			var free = true;

			for (var j = 0; j < array_length(places) && free; j++) {
				free = (point_distance(spot_x, spot_y, places[j][0], places[j][1]) >= gap);
			}

			for (var j = 0; j < array_length(path) && free; j++) {
				free = (point_distance(spot_x, spot_y, path[j][0], path[j][1]) >= space - 0.6);
			}

			if (free) {
				array_push(places, [spot_x, spot_y]);
			}
		}
	}

	return places;
}

///The closest cherries from "pool" make a letter or a digit, see avo_places_lines
function avo_write(pool, lines, x, y, width, height, gap, color, steps) {
	return avo_gather(pool, avo_places_lines(lines, x, y, width, height, gap), color, steps);
}
#endregion
