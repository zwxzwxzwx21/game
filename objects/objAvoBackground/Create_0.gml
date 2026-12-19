//Use avo_background to create this object
style = "";
alpha = 0;
alpha_goal = 1;
clock = 0;
angle = 0; //For "carousel"
hues = [random(256), 0]; //Colors of its halves, see avo_background_color
hues[1] = (hues[0] + 128) % 256;
offset = 0; //For "checker"
rainbow = false;
