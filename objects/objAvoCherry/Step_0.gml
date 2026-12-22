//Doesn't inherit the event of objPlayerKiller, because that one bounces off blocks

#region Visibility
if (vanish > 0) {
	image_alpha -= vanish;

	if (image_alpha <= 0) {
		instance_destroy();
		exit;
	}
} else {
	if (side != undefined) {
		harmless = (side == objAvoController.mono_side);
	}

	var alpha_max = (harmless) ? dim : 1;

	if (move_steps > 0 && move_ghost) {
		alpha_max = 0.5;
	}

	image_alpha = (fade > 0) ? approach(image_alpha, alpha_max, 1 / fade) : alpha_max;

	if (safe_radius > 0) {
		var dist = point_distance(x, y, safe_x, safe_y);

		if (dist < safe_radius) {
			image_alpha = min(dist / safe_radius, AVO_HARMLESS_ALPHA);
		} else {
			safe_radius = 0; //It can come back after bouncing
		}
	}
}

if (life > 0 && --life == 0) {
	avo_vanish(id, 10);
}

image_xscale = max(image_xscale + grow, 0);
image_yscale = image_xscale;
image_angle += spin;
#endregion

#region Waiting
if (hold > 0) {
	if (--hold > 0) {
		exit;
	}

	speed = held_speed;
	gravity = held_gravity;
}
#endregion

#region Movement
if (move_steps > 0) {
	x += (move_x - x) / move_steps;
	y += (move_y - y) / move_steps;
	move_steps--;
	exit;
}

if (orbiting) {
	if (orbit_steps > 0) {
		var growing = (orbit_target > orbit_radius);
		orbit_radius += (orbit_target - orbit_radius) / orbit_steps;
		orbit_steps--;

		//A circle that has grown out of the screen is over
		if (growing && !orbit_keep && orbit_steps == 0 && (x < 0 || x > room_width || y < 0 || y > room_height)) {
			instance_destroy();
			exit;
		}
	}

	orbit_turn = approach(orbit_turn, orbit_turn_goal, 0.5);
	orbit_angle += orbit_turn;
	x = orbit_x + lengthdir_x(orbit_radius, orbit_angle);
	y = orbit_y + lengthdir_y(orbit_radius, orbit_angle);
	exit;
}

if (curve != 0) {
	direction += curve;
}

if (accel != 0) {
	speed = clamp(speed + accel, speed_min, speed_max);
}

if (drag != 1) {
	speed = max(speed * drag, speed_min);
}
#endregion

#region Borders
var left = (area != undefined) ? area[0] : 0;
var top = (area != undefined) ? area[1] : 0;
var right = (area != undefined) ? area[2] : room_width;
var bottom = (area != undefined) ? area[3] : room_height;

if (wrap) {
	if (x < left || x > right) {
		x += (x < left) ? right - left : left - right;
		avo_reset_trail();
	}
} else if (bounces != 0) {
	var radius_x = sprite_width / 2;
	var radius_y = sprite_height / 2;
	var bounced = false;

	if ((x < left + radius_x && hspeed < 0) || (x > right - radius_x && hspeed > 0)) {
		hspeed *= -1;
		bounced = true;
	}

	if ((y < top + radius_y && vspeed < 0) || (y > bottom - radius_y && vspeed > 0)) {
		vspeed *= -1;
		bounced = true;
	}

	if (bounced && bounces > 0) {
		bounces--;
	}
} else {
	//Removed right after it leaves the screen. Ones that can turn around have to be further away
	var margin = (area != undefined) ? 0 : ((curve == 0 && accel == 0) ? abs(sprite_width) : 300);
	var leaving = (x < left - margin && hspeed < 0) || (x > right + margin && hspeed > 0)
		|| (y < top - margin && vspeed < 0 && gravity == 0) || (y > bottom + margin && vspeed > 0);

	if (leaving) {
		instance_destroy();
	}
}
#endregion
