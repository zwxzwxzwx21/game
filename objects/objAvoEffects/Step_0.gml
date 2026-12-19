flash = max(flash - flash_speed, 0);
marker = max(marker - 1, 0);
clouds_alpha = approach(clouds_alpha, clouds_goal, 0.05);

for (var i = 0; i < array_length(clouds); i++) {
	var cloud = clouds[i];
	cloud.dir += random_range(-8, 8);
	cloud.x += lengthdir_x(cloud.speed, cloud.dir);
	cloud.y += lengthdir_y(cloud.speed, cloud.dir);

	//Turns back when it gets to the walls
	if (cloud.x < 60 || cloud.x > room_width - 60 || cloud.y < 60 || cloud.y > room_height - 60) {
		cloud.dir = point_direction(cloud.x, cloud.y, room_width / 2, room_height / 2) + random_range(-40, 40);
	}
}

if (clouds_alpha == 0 && clouds_goal == 0) {
	clouds = [];
}
