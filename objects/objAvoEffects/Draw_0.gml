#region Black or white player
if (instance_exists(objPlayer) && objAvoController.mono_side != undefined) {
	var white = (objAvoController.mono_side == 1);

	with (objPlayer) {
		gpu_set_fog(true, (white) ? c_black : c_white, 0, 0);

		for (var i = 0; i < 360; i += 45) {
			draw_sprite_ext(sprite_index, image_index, x + lengthdir_x(2, i), y + lengthdir_y(2, i), xscale, image_yscale, image_angle, c_white, 1);
		}

		gpu_set_fog(true, (white) ? c_white : c_black, 0, 0);
		draw_sprite_ext(sprite_index, image_index, x, y, xscale, image_yscale, image_angle, c_white, 1);
		gpu_set_fog(false, c_white, 0, 0);
	}
}
#endregion

#region Dark spots
if (clouds_alpha > 0) {
	for (var i = 0; i < array_length(clouds); i++) {
		var cloud = clouds[i];

		//Many circles on top of each other make a soft edge
		for (var j = 0; j < 8; j++) {
			draw_set_alpha(clouds_alpha * 0.35);
			draw_set_color(#05050A);
			draw_circle(cloud.x, cloud.y, cloud.radius * (1 - j * 0.07), false);
		}
	}

	draw_set_alpha(1);
	draw_set_color(c_white);
}
#endregion

if (marker > 0 && instance_exists(objPlayer)) {
	draw_set_color(c_white);

	for (var i = 0; i < 3; i++) {
		draw_circle(objPlayer.x, objPlayer.y, 14 + marker * 5 + i, true);
	}
}

if (flash > 0) {
	draw_set_alpha(flash);
	draw_set_color(flash_color);
	draw_rectangle(-50, -50, room_width + 50, room_height + 50, false);
	draw_set_alpha(1);
	draw_set_color(c_white);
}
