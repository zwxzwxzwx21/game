clock++;

//Nothing new happens after the player dies
if (step != undefined && instance_exists(objPlayer)) {
	step();
}

if (life > 0 && --life == 0) {
	instance_destroy();
}
