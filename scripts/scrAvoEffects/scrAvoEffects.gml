///Things that are drawn around the cherries: flashes, backgrounds, the second player

///The object in front of everything, creates it when there isn't one
function avo_effects() {
	if (!instance_exists(objAvoEffects)) {
		instance_create_depth(0, 0, 50, objAvoEffects);
	}

	return objAvoEffects.id;
}

///Covers the whole screen with a color that fades out over the given steps
function avo_flash(steps, color = c_white) {
	with (avo_effects()) {
		flash = 1;
		flash_speed = 1 / max(steps, 1);
		flash_color = color;
	}
}

///Dark spots of different sizes that fly around and cover the view. With 0 they go away
function avo_clouds(count) {
	with (avo_effects()) {
		clouds_goal = (count > 0) ? 1 : 0;

		while (array_length(clouds) < count) {
			array_push(clouds, {x: random_range(100, room_width - 100), y: random_range(100, room_height - 100), dir: random(360), speed: random_range(4, 7), radius: random_range(70, 165)});
		}
	}
}

///Makes the picture of a dark spot, it's drawn only once because it needs a lot of circles
function avo_cloud_sprite() {
	var size = 256;
	var surface = surface_create(size, size);
	surface_set_target(surface);
	draw_clear_alpha(c_black, 0);
	gpu_set_blendenable(false); //Every circle replaces the alpha instead of adding to it

	for (var i = size / 2; i > 0; i -= 2) {
		//The middle is completely black, the rest is a smooth way from 1 to 0
		var part = clamp((1 - i / (size / 2)) / 0.65, 0, 1);
		draw_set_alpha(part * part * (3 - 2 * part));
		draw_circle_color(size / 2, size / 2, i, c_black, c_black, false);
	}

	gpu_set_blendenable(true);
	draw_set_alpha(1);
	surface_reset_target();

	var sprite = sprite_create_from_surface(surface, 0, 0, size, size, false, false, size / 2, size / 2);
	surface_free(surface);
	return sprite;
}

///Changes the background: "carousel", "checker", or "" for the normal one
function avo_background(style) {
	with (objAvoBackground) {
		alpha_goal = 0;
	}

	if (style != "") {
		//Behind the player and everything else
		var background = instance_create_depth(0, 0, layer_get_depth("Player") + 60, objAvoBackground);
		background.style = style;
	}
}

///Both halves of the "carousel" background get a new random color, always equally bright
function avo_background_color() {
	with (objAvoBackground) {
		hues[0] = (hues[0] + random_range(50, 200)) % 256;
		hues[1] = (hues[0] + random_range(70, 186)) % 256;
	}
}

///Adds the second player on the other side of the room, or removes it
function avo_twin(on) {
	if (!on) {
		instance_destroy(objAvoTwin);
	} else if (!instance_exists(objAvoTwin)) {
		instance_create_layer(room_width - objPlayer.x, room_height - objPlayer.y, "Player", objAvoTwin);
	}
}

///The player becomes black (0) or white (1) and changes it by shooting, cherries with the same "side" are safe.
//undefined is the normal player
function avo_mono(side) {
	with (objAvoController) {
		mono_side = side;
	}

	global.controls_lock.shoot = (side != undefined);
}

#macro AVO_BOX_SIZE 54 //A box is 4x4 small cherries
#macro AVO_BOX_GAP 80 //Between the middles of boxes

///Box of small black or white cherries. First it's only a hint for "wait" steps, then it kills for "life" steps
function avo_box(x, y, side, wait, life) {
	//Behind the walls
	var box = instance_create_depth(x - AVO_BOX_SIZE / 2, y - AVO_BOX_SIZE / 2, layer_get_depth(AVO_BLOCK_LAYER) + 50, objAvoBox);
	box.side = side;
	box.wait = wait;
	box.life = life;
	return box;
}
