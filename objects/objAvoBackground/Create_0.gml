//Use avo_background to create this object
style = "";
alpha = 0;
alpha_goal = 1;
clock = 0;
angle = 0; //For "carousel"
halves = [0, 4]; //Which colors its halves have, see avo_background_color
light = #4070FF; //Color of the lights on the circle, the rest of the room gets a bit of it
light_now = light;
pulse = 0; //It's brighter right after they change
hue = random(256); //For the rest of them
spots = []; //Random places of the lights in the back, every value is from 0 to 1

for (var i = 0; i < 70; i++) {
	spots[i] = [random(1), random(1), random(1)];
}


//Shapes of "shapes", half of them falls down and the other half goes up. Most of them are small
fakes = [];

for (var i = 0; i < 22; i++) {
	var size = (i % 4 == 0) ? random_range(45, 85) : random_range(12, 30);
	var per_side = (size > 40) ? 4 : 2;
	var kinds = [avo_points_polygon(3, per_side), avo_points_polygon(4, per_side), avo_points_polygon(5, per_side), avo_points_star(5, (size > 40) ? 2 : 1), avo_points_heart(per_side * 5)];

	fakes[i] = {
		points: kinds[irandom(4)],
		x: random(room_width),
		y: random(room_height),
		size: size,
		speed: random_range(0.6, 1.8) * ((i % 2 == 0) ? 1 : -1),
		angle: random(360),
		spin: random_range(-0.8, 0.8),
		color: make_color_hsv(random_range(125, 190), 140, 190)
	};
}

offset = 0; //For "checker"
rainbow = false;
