///Timeline of the avoidance: decides WHAT happens at WHICH second of the song
//
//Every function given to the timeline runs as objAvoController.
//GML functions do NOT remember local variables (var) from the place they were written in,
//so pass values through "arg" or use instance variables of the controller.
//
//	timeline.at(12.5, function() { ... });					once, at 12.5s
//	timeline.beats(14.8, 0.35, 7, function(i) { ... });		7 times, every 0.35s, i = 0..6
//	timeline.every(10, 16, 0.2, function(i) { ... });		every 0.2s between 10s and 16s
//	timeline.during(1, 3, function(progress) { ... });		every step between 1s and 3s, progress = 0..1

#region Rhythm of the song
//The tempo is the same for the whole song. One bar has 4 beats and lasts 1.846s
#macro AVO_BPM 130
#macro AVO_FIRST_BEAT 0.051
#macro AVO_BEAT (60 / AVO_BPM)

///Second of the song when a bar starts, "beat" moves it further: avo_bar(4, 2.5) is bar 4, beat 2 and a half
//Both are counted from 0
function avo_bar(bar, beat = 0) {
	return AVO_FIRST_BEAT + (bar * 4 + beat) * AVO_BEAT;
}

///Second of the song for a number of a frame, like the one that the debug shows
function avo_frame(frame) {
	return frame / AVO_FPS;
}

///Moves a second of the song to the closest quarter of a beat (0.115s), for times written down by ear
function avo_snap(time) {
	var quarter = AVO_BEAT / 4;
	return AVO_FIRST_BEAT + round((time - AVO_FIRST_BEAT) / quarter) * quarter;
}
#endregion

function AvoTimeline(owner) constructor {
	self.owner = owner;
	self.cues = []; //Always sorted by time
	self.next_cue = 0;
	self.spans = [];

	static at = function(time, func, arg = 0) {
		var pos = array_length(cues);

		while (pos > next_cue && cues[pos - 1].time > time) {
			pos--;
		}

		array_insert(cues, pos, {time: time, func: method(owner, func), arg: arg});
	}

	static beats = function(start, interval, count, func) {
		for (var i = 0; i < count; i++) {
			at(start + interval * i, func, i);
		}
	}

	static every = function(from, to, interval, func) {
		beats(from, interval, ceil((to - from) / interval), func);
	}

	static during = function(from, to, func) {
		array_push(spans, {from: from, to: to, func: method(owner, func)});
	}

	//Moves to the given time without running anything that was before it
	static seek = function(time) {
		next_cue = 0;

		while (next_cue < array_length(cues) && cues[next_cue].time < time) {
			next_cue++;
		}
	}

	static update = function(time) {
		while (next_cue < array_length(cues) && cues[next_cue].time <= time) {
			var cue = cues[next_cue++];
			cue.func(cue.arg);
		}

		for (var i = 0; i < array_length(spans); i++) {
			var span = spans[i];

			if (time >= span.from && time <= span.to) {
				span.func((time - span.from) / (span.to - span.from));
			}
		}
	}
}

///Shakes the screen, the strength (in pixels) fades out over the given steps
function avo_shake(strength, steps) {
	with (objAvoController) {
		shake_strength = strength;
		shake_steps = steps;
		shake_left = steps;
	}
}

///Zooms the camera in on the player, 1 is the whole room
function avo_zoom(zoom) {
	with (objAvoController) {
		cam_goal = zoom;
	}
}

///The camera stays in one place from now on and the player has to stay in its view, until the next avo_scene
function avo_camera_fix(x, y, zoom) {
	with (objAvoController) {
		cam_fixed = [x, y];
		cam_x = x;
		cam_y = y;
		cam_zoom = zoom;
		cam_goal = zoom + 0.0001; //So it's set right away
	}
}

///Is the player out of the view of the camera set by avo_camera_fix
function avo_camera_left() {
	var width = room_width / objAvoController.cam_goal / 2;
	var height = room_height / objAvoController.cam_goal / 2;
	return (abs(AVO_PLAYER.x - objAvoController.cam_fixed[0]) > width + 4 || abs(AVO_PLAYER.y - objAvoController.cam_fixed[1]) > height + 8);
}

///The camera turns to both sides like a pendulum: "angle" is the furthest it gets, "period" is how many seconds
//it takes to go to one side, to the other and back. With 0 it gets straight again
function avo_wobble(angle, period = 1) {
	with (objAvoController) {
		cam_wobble = angle;
		cam_period = period;
		cam_start = time;
	}
}

#macro AVO_DEATH_STEPS 160 //3.2 seconds
#macro AVO_DEATH_SLOW 0.6 //How slow the attack gets behind the broken glass
#macro AVO_DEATH_PITCH 0.3 //How slow and low the song gets

///Slows the song down and fades it out, the game over music starts when it's gone
function avo_slow_song() {
	with (objAvoController) {
		death_steps = AVO_DEATH_STEPS;
	}
}

///Pausing deactivates the controller but not the sound. The controller resumes it when it's active again
function avo_pause_song() {
	with (objAvoController) {
		if (audio_exists(song_inst)) {
			audio_pause_sound(song_inst);
		}
	}
}
