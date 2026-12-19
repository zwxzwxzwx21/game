#region Glow
gpu_set_blendmode(bm_add);

with (objAvoCherry) {
	if (glow > 0 && visible) {
		draw_circle_color(x, y, (bbox_right - bbox_left) / 2 * glow, merge_color(c_black, tint ?? image_blend, 0.75 * image_alpha), c_black, false);
	}
}

gpu_set_blendmode(bm_normal);
#endregion

//All trails together right behind the cherries, so they never cover one that kills
with (objAvoCherry) {
	if (visible) {
		avo_draw_trail();

		//Black and white cherries have to be visible on every background
		if (side != undefined) {
			var outline = image_xscale + 0.25;
			draw_sprite_ext(sprite_index, image_index, x, y, outline, outline, image_angle, (side == 1) ? #202020 : #F0F0F0, image_alpha);
		}
	}
}
