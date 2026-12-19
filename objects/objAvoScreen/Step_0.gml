clock++;
grey = min(grey + grey_speed, 1);
fade -= fade_speed;
marker = max(marker - 1, 0);

if (fade <= 0 && marker == 0) {
	instance_destroy();
}
