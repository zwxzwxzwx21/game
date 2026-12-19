var fill = (side == 1) ? c_white : c_black;
var outline = (side == 1) ? #202020 : #F0F0F0;
var gap = AVO_BOX_SIZE / 4;

for (var i = 0; i < 16; i++) {
	var cherry_x = x + gap * (i % 4 + 0.5);
	var cherry_y = y + gap * (i div 4 + 0.5);
	draw_sprite_ext(sprAvoCherry, 0, cherry_x, cherry_y, 0.68, 0.68, 0, outline, image_alpha);
	draw_sprite_ext(sprAvoCherry, 0, cherry_x, cherry_y, 0.5, 0.5, 0, fill, image_alpha);
}
