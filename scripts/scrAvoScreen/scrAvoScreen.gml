//The screen freezes as a grey picture, and the player keeps playing in a smaller part of it.
//The player left on the picture is only a part of it, so it always stays in the exact same pose

#macro AVO_BLOCK_LAYER "Assets" //Where the pictures of the blocks are

///Takes a picture of everything that is visible, it turns grey over the given steps
function avo_screen_freeze(steps) {
	if (!instance_exists(objAvoScreen)) {
		//Right behind the player
		instance_create_depth(0, 0, layer_get_depth("Player") + 50, objAvoScreen);
	}

	avo_screen_picture(0, 0, room_width, room_height, steps);
	layer_set_visible(AVO_BLOCK_LAYER, false); //The blocks would cover the picture, but they are on it too
}

///Does the same with the part of the screen that was being played, and closes it
function avo_screen_freeze_panel(steps) {
	with (objAvoScreen) {
		if (panel != undefined) {
			//A bit bigger because of the white border
			avo_screen_picture(panel[0] - 2, panel[1] - 2, panel[2] - panel[0] + 4, panel[3] - panel[1] + 4, steps);
			avo_screen_clear_panel();
		}
	}
}

///Called by the functions above
function avo_screen_picture(x, y, width, height, steps) {
	var scale_x = surface_get_width(application_surface) / room_width;
	var scale_y = surface_get_height(application_surface) / room_height;

	array_push(objAvoScreen.pictures, {
		sprite: sprite_create_from_surface(application_surface, x * scale_x, y * scale_y, width * scale_x, height * scale_y, false, false, 0, 0),
		x: x,
		y: y,
		width: width,
		height: height,
		grey: 0,
		grey_speed: 1 / max(steps, 1)
	});
}

///Opens the part of the screen to play in. It goes from the top to the bottom of the room, so only the sides get walls
//"style" is "water", "fall", "bars" or "room", water also lets the player swim
function avo_screen_panel(left, right, style) {
	with (objAvoScreen) {
		avo_screen_clear_panel();
		panel = [left, 32, right, room_height - 32];
		panel_style = style;

		var walls = [left - 32, right];

		for (var i = 0; i < 2; i++) {
			var wall = instance_create_layer(walls[i], 32, "Blocks", objBlock);
			wall.image_yscale = (room_height - 64) / 32;
			array_push(panel_parts, wall);
		}

		if (style == "water") {
			var water = instance_create_layer(left, 32, "Water", objWater2);
			water.image_xscale = (right - left) / water.sprite_width;
			water.image_yscale = (room_height - 64) / water.sprite_height;
			water.visible = false;
			array_push(panel_parts, water);
		}

		return panel;
	}
}

///Called by objAvoScreen
function avo_screen_clear_panel() {
	for (var i = 0; i < array_length(panel_parts); i++) {
		instance_destroy(panel_parts[i]);
	}

	panel_parts = [];
	panel = undefined;
}

///All pictures fade out and the whole room can be used again
function avo_screen_unfreeze(steps) {
	with (objAvoScreen) {
		avo_screen_clear_panel();
		fade_speed = 1 / max(steps, 1);
	}

	layer_set_visible(AVO_BLOCK_LAYER, true);
}

///Moves the player and shows the new place with a closing circle
function avo_move_player(x, y) {
	with (AVO_PLAYER) {
		self.x = x;
		self.y = y;
		xprevious = x;
		yprevious = y;
		xsafe = x;
		ysafe = y;
		hspd = 0;
		vspd = 0;
		home_x = x; //Only the ghost needs it
		home_y = y;
		reset_jumps();
	}

	if (!objAvoController.dead) {
		avo_effects().marker = 15;
	}
}

///Removes every platform, only the walls around the room stay. avo_restore_platforms can bring them back
function avo_remove_platforms() {
	removed_blocks = [];
	removed_sprites = [];

	with (objBlock) {
		if (bbox_left >= 32 && bbox_top >= 32 && bbox_right < room_width - 32 && bbox_bottom < room_height - 32) {
			array_push(other.removed_blocks, [x, y, image_xscale, image_yscale]);
			instance_destroy();
		}
	}

	//The blocks are invisible, what you see are separate sprites
	var elements = layer_get_all_elements(AVO_BLOCK_LAYER);

	for (var i = 0; i < array_length(elements); i++) {
		if (layer_get_element_type(elements[i]) == layerelementtype_sprite) {
			var element_x = layer_sprite_get_x(elements[i]);
			var element_y = layer_sprite_get_y(elements[i]);

			if (element_x >= 32 && element_y >= 32 && element_x < room_width - 32 && element_y < room_height - 32) {
				array_push(removed_sprites, [layer_sprite_get_sprite(elements[i]), element_x, element_y, layer_sprite_get_xscale(elements[i]), layer_sprite_get_yscale(elements[i])]);
				layer_sprite_destroy(elements[i]);
			}
		}
	}
}

///Brings back the platforms removed by the function above
function avo_restore_platforms() {
	for (var i = 0; i < array_length(removed_blocks); i++) {
		var block = removed_blocks[i];
		var inst = instance_create_layer(block[0], block[1], "Blocks", objBlock);
		inst.image_xscale = block[2];
		inst.image_yscale = block[3];
	}

	for (var i = 0; i < array_length(removed_sprites); i++) {
		var picture = removed_sprites[i];
		var element = layer_sprite_create(AVO_BLOCK_LAYER, picture[1], picture[2], picture[0]);
		layer_sprite_xscale(element, picture[3]);
		layer_sprite_yscale(element, picture[4]);
	}

	removed_blocks = [];
	removed_sprites = [];
	room_empty = false;
}
