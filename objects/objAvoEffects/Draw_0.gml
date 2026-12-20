#region Black or white player
if (!objAvoController.dead && objAvoController.mono_side != undefined && objAvoController.mono_alpha > 0) {
	var alpha = objAvoController.mono_alpha;
	var white = (objAvoController.mono_side == 1);

	with (AVO_PLAYER) {
		gpu_set_fog(true, (white) ? c_black : c_white, 0, 0);

		for (var i = 0; i < 360; i += 45) {
			draw_sprite_ext(sprite_index, image_index, x + lengthdir_x(2, i), y + lengthdir_y(2, i), xscale, image_yscale, image_angle, c_white, alpha);
		}

		gpu_set_fog(true, (white) ? c_white : c_black, 0, 0);
		draw_sprite_ext(sprite_index, image_index, x, y, xscale, image_yscale, image_angle, c_white, alpha);
		gpu_set_fog(false, c_white, 0, 0);
	}
}
#endregion

#region Dark spots
if (clouds_alpha > 0) {
	if (!sprite_exists(cloud_sprite)) {
		cloud_sprite = avo_cloud_sprite();
	}

	for (var i = 0; i < array_length(clouds); i++) {
		var cloud = clouds[i];
		var scale = cloud.radius * 2 / sprite_get_width(cloud_sprite);
		draw_sprite_ext(cloud_sprite, 0, cloud.x, cloud.y, scale, scale, 0, c_white, clouds_alpha);
	}
}
#endregion

if (marker > 0) {
	draw_set_color(c_white);

	for (var i = 0; i < 3; i++) {
		draw_circle(AVO_PLAYER.x, AVO_PLAYER.y, 14 + marker * 5 + i, true);
	}
}

if (flash > 0) {
	draw_set_alpha(flash);
	draw_set_color(flash_color);
	draw_rectangle(-50, -50, room_width + 50, room_height + 50, false);
	draw_set_alpha(1);
	draw_set_color(c_white);
}
