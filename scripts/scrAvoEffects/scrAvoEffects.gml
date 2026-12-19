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

///Dark spots that fly around and cover the view. With 0 they go away
function avo_clouds(count, radius = 60) {
	with (avo_effects()) {
		clouds_goal = (count > 0) ? 1 : 0;

		while (array_length(clouds) < count) {
			array_push(clouds, {x: random_range(100, room_width - 100), y: random_range(100, room_height - 100), dir: random(360), speed: random_range(2, 3), radius: radius * random_range(0.8, 1.2)});
		}
	}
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
#macro AVO_BOX_GAP 76 //Between the middles of boxes

///Box of small black or white cherries. First it's only a hint for "wait" steps, then it kills for "life" steps
function avo_box(x, y, side, wait, life, drift = 0) {
	//Behind the walls
	var box = instance_create_depth(x - AVO_BOX_SIZE / 2, y - AVO_BOX_SIZE / 2, layer_get_depth(AVO_BLOCK_LAYER) + 50, objAvoBox);
	box.side = side;
	box.wait = wait;
	box.life = life;
	box.drift = drift;
	return box;
}
