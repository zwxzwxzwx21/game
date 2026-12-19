if (!instance_exists(objPlayer)) {
	instance_create_layer(x, y, "Player", objBloodEmitter);
	instance_destroy();
	exit;
}

x = room_width - objPlayer.x;
y = room_height - objPlayer.y;
mask_index = objPlayer.mask_index;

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
