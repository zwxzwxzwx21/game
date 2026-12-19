if (surface_exists(screen)) {
	surface_free(screen);
}

if (global.avo_frozen) {
	global.avo_frozen = false;
	global.avo_stepping = false;
	global.controls_lock.pause = false;
}
