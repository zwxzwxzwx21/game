#region Glow
gpu_set_blendmode(bm_add);

with (objAvoCherry) {
	if (glow > 0 && visible) {
		draw_circle_color(x, y, 10.5 * image_xscale * glow, merge_color(c_black, image_blend, 0.6 * image_alpha), c_black, false);
	}
}

gpu_set_blendmode(bm_normal);
#endregion

//All trails together right behind the cherries, so they never cover one that kills
with (objAvoCherry) {
	if (visible) {
		avo_draw_trail();
	}
}
