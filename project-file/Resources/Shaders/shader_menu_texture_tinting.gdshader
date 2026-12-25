shader_type canvas_item;

// This is more like a 'whitescale' effect since this script doesn't consider what the lighting
// and volumetric fog would look like for this effect, but whatever. I do NOT wanna figure out
// how to interpolate that.
uniform float greyscale_effect = 0.05;


void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	//COLOR = texture(TEXTURE, SCREEN_UV); // Makes the texture map to screen. Looks funny.
	COLOR = texture(TEXTURE, UV);
	//COLOR.rgb = vec3( (COLOR.r + COLOR.g + COLOR.b) ) / 3.0; // Greyscaling.
	COLOR.r = COLOR.r + ( (1.0 - COLOR.r) * greyscale_effect );
	COLOR.g = COLOR.g + ( (1.0 - COLOR.g) * greyscale_effect );
	COLOR.b = COLOR.b + ( (1.0 - COLOR.b) * greyscale_effect );
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
