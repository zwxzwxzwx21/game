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

///Size of the "corridor" background at a place in it, from 0 (its end) to 1 (the camera)
function avo_corridor_size(part) {
	return 0.03 + 1.5 * power(part, 2.4);
}

#macro AVO_FAKE_ALPHA 0.5 //How visible the fake shapes of "shapes" are

///Changes the background: "carousel", "checker", "tunnel", "stars", "night", "rays", "diamonds", "shapes", "corridor", "dusk", "halo", "vortex", "stripes", "evil", "miku", or "" for the normal one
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

//Colors of the "carousel" background: at the edge and in the middle. The middle isn't just darker,
//it's another color, otherwise orange and yellow look muddy
#macro AVO_HALF_COLORS global.avo_half_colors
global.avo_half_colors = [
	[ #FF3B4E, #7A0A4A], [ #FF7A14, #C80A40], [ #FFE21E, #FF5A00], [ #3DF27A, #006A70],
	[ #3BE8FF, #0A46B8], [ #4C7DFF, #2A148C], [ #A65CFF, #3B0F8C], [ #FF6BD0, #8A1478]
];

///Both halves of the "carousel" background get new colors, never one of the two that were there before
function avo_background_color() {
	with (objAvoBackground) {
		var count = array_length(AVO_HALF_COLORS);
		var old = [halves[0], halves[1]];

		do {
			halves[0] = irandom(count - 1);
			halves[1] = (halves[0] + irandom_range(2, count - 2)) % count; //Not a similar one
		} until (!array_contains(old, halves[0]) && !array_contains(old, halves[1]));

		pulse = 1;
	}
}

///Soft light around the player and around "area" ([left, top, right, bottom]) until the next attack.
//"ghosts" is a list of steps: the player is also drawn where it was that many steps ago, so a few of them run after it
function avo_light(color, area = undefined, ghosts = [], strength = 1) {
	return avo_draw(layer_get_depth("Player") + 10, -1, function() {
		gpu_set_blendmode(bm_add);

		if (area != undefined) {
			//Smaller and smaller rectangles on each other
			draw_set_color(merge_color(c_black, color, 0.07 * strength));

			for (var i = 1; i <= 8; i++) {
				draw_roundrect_ext(area[0] - i * 3, area[1] - i * 3, area[2] + i * 3, area[3] + i * 3, i * 6, i * 6, false);
			}
		}

		if (!objAvoController.dead && instance_exists(AVO_PLAYER)) {
			draw_circle_color(AVO_PLAYER.x, AVO_PLAYER.y, 34 * (0.5 + 0.5 * strength), merge_color(c_black, color, 0.5 * strength), c_black, false);
		}

		gpu_set_blendmode(bm_normal);

		//The oldest one first, the closer the more visible
		for (var i = array_length(ghosts) - 1; i >= 0; i--) {
			if (array_length(places) > ghosts[i]) {
				var place = places[array_length(places) - 1 - ghosts[i]];
				var ghost_alpha = lerp(0.68, 0.32, i / max(array_length(ghosts) - 1, 1));

				//Not where the player is now, otherwise it would look like a shadow
				if (point_distance(place.x, place.y, AVO_PLAYER.x, AVO_PLAYER.y) > 4) {
					gpu_set_blendmode(bm_add);
					draw_circle_color(place.x, place.y, 22 * (0.5 + 0.5 * strength), merge_color(c_black, color, 0.45 * ghost_alpha * strength), c_black, false);
					gpu_set_blendmode(bm_normal);
					draw_sprite_ext(place.sprite, place.image, place.x, place.y, place.xscale, place.yscale, 0, c_white, ghost_alpha);

					//The player is dark, so a bit of light on it
					gpu_set_blendmode(bm_add);
					draw_sprite_ext(place.sprite, place.image, place.x, place.y, place.xscale, place.yscale, 0, color, ghost_alpha * 0.6);
					gpu_set_blendmode(bm_normal);
				}
			}
		}
	}, {color: color, area: area, ghosts: ghosts, strength: strength, places: []}, function() {
		if (array_length(ghosts) == 0) {
			return;
		}

		if (objAvoController.dead) {
			places = [];
		} else {
			with (AVO_PLAYER) {
				array_push(other.places, {x: x, y: y, sprite: sprite_index, image: image_index, xscale: xscale * sign(global.grav), yscale: image_yscale});
			}

			if (array_length(places) > ghosts[array_length(ghosts) - 1] + 1) {
				array_delete(places, 0, 1);
			}
		}
	});
}

///Adds the second player on the other side of the room, or removes it
function avo_twin(on) {
	if (!on || objAvoController.dead) {
		instance_destroy(objAvoTwin);
	} else if (!instance_exists(objAvoTwin)) {
		instance_create_layer(room_width - AVO_PLAYER.x, room_height - AVO_PLAYER.y, "Player", objAvoTwin);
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
