shader_type canvas_item;

void vertex() {
	UV.x -= TIME * -0.5 * 0.125; // I tried to use exponents for 2**5, and got an error.
	UV.y += TIME * 0.5 * 0.125; // Guess I need to study shader scripts, too.
}

// No longer modifying this script.
