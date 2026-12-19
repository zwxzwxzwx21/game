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
//	bounces		how many times it bounces off the room borders, -1 is infinite
//	delay		steps to wait in place before moving
//	travel		steps of moving before it stops in place
//	fade		steps of fading in, it can't kill until it's fully visible
//	life		steps until it disappears
//	harmless	never kills (looks the same)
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
			case "speed_min": speed_min = value; break;
			case "speed_max": speed_max = value; break;
			case "bounces": bounces = value; break;
			case "delay": wait = value; break;
			case "travel": travel = value; break;
			case "fade": fade = value; image_alpha = 0; break;
			case "life": life = value; break;
			case "harmless": harmless = value; break;
			default: show_error($"avo_cherry: there is no option called \"{names[i]}\"", true);
		}
	}

	if (harmless) {
		image_alpha = min(image_alpha, AVO_HARMLESS_ALPHA);
	}

	if (wait > 0) {
		avo_hold(id, wait);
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
			speed = full_speed * multiplier;
		}
	}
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
		vanish = 1 / max(steps, 1);
	}
}
