shader_type canvas_item;
// I'm already intimidated. Anyways, this is a .gdshader file!

// It's what's responsible for making the scene in _demo_scrolling_background.tscm work.
// I'm not used to shader work, but I'd advise against messing with this script unless you know what
//   you're doing, since I'm pretty sure changes are saved almost immediately after typing.
// Notes are included just like everywhere else.

// If you want to do this on your own, see TextureRect's properties:
//   ``` Inspector panel, with item selected (I'm pretty sure default placement is rightside)
//   CanvasItem > Texture > Repeat: Enabled
//   ```
// Since we're moving the texture infinitely (since position * 'elapsed time' is infinite), enabling
//   repeat in the inspector will have texture always repeat, and thus always scrolling.


void vertex() { // System function: "Called for every vertex the material is visible on."
	
	// Here, I find desired direction by calculating what the point is on an imaginary circle (that
	//   doesn't exist in here) with the following two equations:
	//      cartesian point 'x': radius * cos(angle)
	//      cartesian point 'y': radius * sin(angle)
	//   Note: 'angle' parameter is Theta/θ. Range is '[0, 360[' (can't be 360), and starts counting
	//     counter-clockwise from the rightmost point in a circle. I don't need a radius value since
	//     I only care about finding out what direction to aim at and multiplying by speed. I do
	//     NOT want to figure out how to do this math in a shader script, so I'm doing this
	//     externally with some quick help from a visualizer at this site and adjusting final values
	//     for this engine's coordinates being left-handed Y down:
	//             Website: [ https://www.mathopenref.com/coordparamcircle.html ]
	UV.x -= TIME * -0.974370065 * 0.03; // I tried to use exponents for 2**5, and got an error.
	UV.y += TIME * 0.224951054 * 0.03; // Guess I need to study shader scripts, too.
	
}

// No longer modifying this script.
