///Creates a cherry. Speeds are in pixels per step (the game runs at 50 steps per second)
//
//Everything besides the position, direction and speed goes into "opts", for example:
//	avo_cherry(400, 0, 270, 4, {color: c_red, curve: 1, bounces: 2});
//
//	color		color of the cherry
//	scale		size, 1 is normal
//	grow		how much the size changes each step
//	spin		how much the sprite rotates each step
//	grav		gravity, 0.1 - 0.3 is a good range
//	grav_dir	direction of the gravity, 270 (down) by default
//	curve		how many degrees the direction turns each step
//	accel		how much the speed changes each step
//	speed_min	limits for "accel"
//	speed_max
//	drag		half of the speed is gone after this many steps, then half of the rest... It stops at speed_min
//	bounces		how many times it bounces off the room borders, -1 is infinite
//	delay		steps to wait in place before moving
//	travel		steps of moving before it stops in place
//	fade		steps of fading in, it can't kill until it's fully visible
//	life		steps until it fades out
//	harmless	never kills (looks the same)
//	dim			how visible it is while it's harmless, 0.3 is see-through
//	area		[left, top, right, bottom] to bounce off or disappear at, the whole room by default
//	wrap		true to come back on the other side of the area
//	trail		length of its trail, 1 is normal, 0 is none
//	glow		light around it, 2 reaches twice as far as the cherry
//	sprite		another sprite than the cherry, "frame" is the image of it
//	side		0 = black, 1 = white, see avo_mono. It also changes the color
//	outline		color of a thin line around it
//	tint		color of the glow and the trail, for sprites that already have colors
function avo_cherry(x, y, dir, spd, opts = undefined) {
	var cherry = instance_create_layer(x, y, AVO_LAYER, objAvoCherry);

	with (cherry) {
		direction = dir;
		speed = spd;
		full_speed = spd;
		gravity_direction = 270;

		if (opts != undefined) {
			avo_cherry_options(opts);
		}
	}

	return cherry;
}

///Applies "opts" to the cherry that calls it
function avo_cherry_options(opts) {
	var names = struct_get_names(opts);
	var wait = 0;

	for (var i = 0; i < array_length(names); i++) {
		var value = opts[$ names[i]];

		switch (names[i]) {
			case "color": image_blend = value; break;
			case "scale": image_xscale = value; image_yscale = value; break;
			case "grow": grow = value; break;
			case "spin": spin = value; break;
			case "grav": gravity = value; break;
			case "grav_dir": gravity_direction = value; break;
			case "curve": curve = value; break;
			case "accel": accel = value; break;
			case "drag": drag = power(0.5, 1 / value); break;
			case "speed_min": speed_min = value; break;
			case "speed_max": speed_max = value; break;
			case "bounces": bounces = value; break;
			case "delay": wait = value; break;
			case "travel": travel = value; break;
			case "fade": fade = value; image_alpha = 0; break;
			case "life": life = value; break;
			case "harmless": harmless = value; break;
			case "dim": dim = value; break;
			case "area": area = value; break;
			case "wrap": wrap = value; break;
			case "glow": glow = value; break;
			case "trail": trail_length = value; avo_reset_trail(); break;
			case "outline": outline = value; break;
			case "tint": tint = value; break;
			case "side": side = value; image_blend = (value == 1) ? c_white : c_black; outline = (value == 1) ? #202020 : #F0F0F0; harmless = (value == objAvoController.mono_side); break;
			case "sprite": sprite_index = value; break;
			case "frame": image_index = value; break;
			default: show_error($"avo_cherry: there is no option called \"{names[i]}\"", true);
		}
	}

	if (harmless) {
		image_alpha = min(image_alpha, dim);
	}

	if (wait > 0) {
		avo_hold(id, wait);
	}
}

///Changes the options of a cherry that already exists
function avo_cherry_set(cherry, opts) {
	with (cherry) {
		avo_cherry_options(opts);
	}
}

//In front of the blocks, on "Fruits" the platforms would hide the cherries
#macro AVO_LAYER "Effects"

//The engine only kills when image_alpha is exactly 1, so this looks solid but is safe
#macro AVO_HARMLESS_ALPHA 0.99

///Stops a cherry in place, after the given steps it continues like before
function avo_hold(cherry, steps) {
	with (cherry) {
		if (hold == 0) {
			held_speed = speed;
			held_gravity = gravity;
		}

		hold = steps;
		speed = 0;
		gravity = 0;
	}
}

///Changes the speed of a whole group. 0 stops it, 1 is the speed it was created with, 0.5 is half of that
function avo_set_speed(cherries, multiplier) {
	for (var i = 0; i < array_length(cherries); i++) {
		//Does nothing for cherries that are already gone
		with (cherries[i]) {
			drag = 1;
			speed = full_speed * multiplier;
		}
	}
}

///Changes the color of a whole group
function avo_set_color(cherries, color) {
	for (var i = 0; i < array_length(cherries); i++) {
		with (cherries[i]) {
			image_blend = color;
		}
	}
}

///Moves a cherry to a place in the given steps and stops it there. A "ghost" can't kill on the way
function avo_fly_to(cherry, x, y, steps, ghost = false) {
	with (cherry) {
		move_x = x;
		move_y = y;
		move_steps = max(steps, 1);
		move_ghost = ghost;
		orbiting = false;
		hold = 0;
		speed = 0;
		gravity = 0;
		curve = 0;
		accel = 0;
		drag = 1;
	}
}

///Cherries fly away from the player faster and faster. Takes an array
function avo_fly_away(cherries, speed_limit = 20) {
	var target = avo_target();

	for (var i = 0; i < array_length(cherries); i++) {
		with (cherries[i]) {
			move_steps = 0;
			orbiting = false;
			wrap = false;
			hold = 0;
			bounces = 0;
			area = undefined;
			gravity = 0;
			curve = 0;
			direction = point_direction(target.x, target.y, x, y);
			speed = 4;
			accel = 1.5;
			drag = 1;
			speed_min = 0;
			speed_max = speed_limit;
		}
	}
}

///Every cherry goes dark and breaks up into small pieces that fly up
function avo_evaporate() {
	with (objAvoCherry) {
		if (vanish == 0) {
			repeat ((instance_number(objAvoCherry) > 400) ? 1 : 2) {
				var piece = avo_cherry(x + random_range(-6, 6), y + random_range(-6, 6), random_range(60, 120), random_range(1, 3), {scale: image_xscale * 0.4, color: merge_color(image_blend, c_black, 0.4), harmless: true});
				piece.vanish = random_range(0.03, 0.06);
			}

			side = undefined;
			outline = undefined;
			image_blend = merge_color(image_blend, c_black, 0.7);
			speed *= 0.2;
			grow = 0.04;
			avo_vanish(id, 14);
		}
	}
}

///Colors of the rainbow one after another, "index" can be any number from 0 up
function avo_rainbow(index) {
	static colors = [c_red, c_orange, c_yellow, c_lime, c_aqua, #3060FF, c_fuchsia];
	return colors[floor(index) % array_length(colors)];
}

///The same colors, but with smooth ways between them
function avo_rainbow_smooth(index) {
	return merge_color(avo_rainbow(index), avo_rainbow(index + 1), frac(index));
}

///Makes cherries harmless and fades them out. Takes one cherry, an array, or objAvoCherry for all of them
function avo_vanish(cherries, steps) {
	if (is_array(cherries)) {
		for (var i = 0; i < array_length(cherries); i++) {
			avo_vanish(cherries[i], steps);
		}

		return;
	}

	with (cherries) {
		harmless = true;
		image_alpha = min(image_alpha, AVO_HARMLESS_ALPHA); //Right now, not in the next step
		vanish = 1 / max(steps, 1);
	}
}

#region Trail
#macro AVO_TRAIL_STEPS 6 //How many past positions are remembered, a standing cherry loses its trail after that
#macro AVO_TRAIL_COUNT 11 //The most cherries in one trail. Both are for the normal length
#macro AVO_TRAIL_GAP 4 //Pixels between them

///Forgets the last positions, for cherries that have been moved somewhere else
function avo_reset_trail() {
	trail_steps = max(round(AVO_TRAIL_STEPS * trail_length), 1);
	trail_pos = 0;
	trail_x = array_create(trail_steps, x);
	trail_y = array_create(trail_steps, y);
}

///Draws smaller, darker and more see-through cherries behind the one that calls it
function avo_draw_trail() {
	static ghost_x = [];
	static ghost_y = [];

	var most = round(AVO_TRAIL_COUNT * trail_length);
	var count = 0;
	var next = AVO_TRAIL_GAP;
	var done = 0;
	var from_x = x;
	var from_y = y;

	//Goes back along the path, so the gaps are the same at every speed
	for (var i = 0; i < trail_steps && count < most; i++) {
		var pos = (trail_pos - i + trail_steps) % trail_steps;
		var to_x = trail_x[pos];
		var to_y = trail_y[pos];
		var dist = point_distance(from_x, from_y, to_x, to_y);

		while (count < most && next <= done + dist) {
			var part = (next - done) / dist;
			ghost_x[count] = lerp(from_x, to_x, part);
			ghost_y[count] = lerp(from_y, to_y, part);
			count++;
			next += AVO_TRAIL_GAP;
		}

		done += dist;
		from_x = to_x;
		from_y = to_y;
	}

	var color = merge_color(tint ?? image_blend, c_black, 0.3);

	//The furthest one first, the bigger ones have to be on top
	for (var i = count - 1; i >= 0; i--) {
		var left = 1 - (i + 1) / (count + 1);
		var scale = image_xscale * lerp(0.35, 1, left);
		draw_sprite_ext(sprite_index, image_index, ghost_x[i], ghost_y[i], scale, scale, image_angle, color, image_alpha * 0.6 * left);
	}
}
#endregion
