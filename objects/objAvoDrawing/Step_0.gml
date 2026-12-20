clock++;

if (step != undefined) {
	step();
}

if (life > 0 && --life == 0) {
	instance_destroy();
}
