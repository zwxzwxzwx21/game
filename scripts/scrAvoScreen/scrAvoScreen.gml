//The screen freezes as a grey picture, and the player keeps playing in a smaller part of it.
//The player left on the picture is only a part of it, so it always stays in the exact same pose

#macro AVO_BLOCK_LAYER "Assets" //Where the pictures of the blocks are

///Takes a picture of everything that is visible, it turns grey over the given steps
function avo_screen_freeze(steps) {
	//Right behind the player
	var screen = instance_create_depth(0, 0, layer_get_depth("Player") + 50, objAvoScreen);
	screen.picture = sprite_create_from_surface(application_surface, 0, 0, surface_get_width(application_surface), surface_get_height(application_surface), false, false, 0, 0);
	screen.grey_speed = 1 / max(steps, 1);
	layer_set_visible(AVO_BLOCK_LAYER, false); //The blocks would cover the picture, but they are on it too
}

///Opens the part of the screen to play in. It goes from the top to the bottom of the room, so only the sides get walls
//"style" is "water" or "fall", water also lets the player swim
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

///The picture fades out and the whole room can be used again
function avo_screen_unfreeze(steps) {
	with (objAvoScreen) {
		avo_screen_clear_panel();
		fade_speed = 1 / max(steps, 1);
	}

	layer_set_visible(AVO_BLOCK_LAYER, true);
}

///Moves the player and shows the new place with a closing circle
function avo_move_player(x, y) {
	with (objPlayer) {
		self.x = x;
		self.y = y;
		xprevious = x;
		yprevious = y;
		xsafe = x;
		ysafe = y;
		hspd = 0;
		vspd = 0;
		reset_jumps();
	}

	with (objAvoScreen) {
		marker = 15;
	}
}

///Removes every platform, only the walls around the room stay
function avo_remove_platforms() {
	with (objBlock) {
		if (bbox_left >= 32 && bbox_top >= 32 && bbox_right < room_width - 32 && bbox_bottom < room_height - 32) {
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
				layer_sprite_destroy(elements[i]);
			}
		}
	}
}
