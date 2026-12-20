//Use avo_background to create this object
style = "";
alpha = 0;
alpha_goal = 1;
clock = 0;
angle = 0; //For "carousel"
halves = [0, 4]; //Which colors its halves have, see avo_background_color
pulse = 0; //It's brighter right after they change
hue = random(256); //For the rest of them
spots = []; //Random places of the lights in the back, every value is from 0 to 1

for (var i = 0; i < 70; i++) {
	spots[i] = [random(1), random(1), random(1)];
}

offset = 0; //For "checker"
rainbow = false;
