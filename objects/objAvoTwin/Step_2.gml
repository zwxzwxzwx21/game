x = room_width - AVO_PLAYER.x;
y = room_height - AVO_PLAYER.y;
mask_index = AVO_PLAYER.mask_index;

//The same rules as for the player, see the end of its End Step
var list = ds_list_create();
var count = instance_place_list(x, y, objPlayerKiller, list, false);
var dead = false;

for (var i = 0; i < count; i++) {
	if (list[| i].image_alpha == 1 && list[| i].visible) {
		dead = true;
	}
}

ds_list_destroy(list);

if (dead) {
	kill_player();
}
