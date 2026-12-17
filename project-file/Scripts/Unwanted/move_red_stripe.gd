extends TextureRect
## WARNING: Failed idea, using ghshaders without trying to make microadjustments is better for my 
##   sanity. This is going to be deleted later.

var initial_position : Vector2 = Vector2 (
	-329.0,
	-666.0
)

# This script doesn't need to exist; Delete when ready.

# You might be able to tell that I'm losing patience with naming after trying to render in Blender 
#   for a week straight just for my computer to not be able to handle .ogg/.ogv files in Godot. Why 
#   .ogv? According to a bunch of reputable-enough youtube tutorials, that's the way to handle this.
#   The visual effect I'm seeing on my low-end computer could be useful in a good "glitchy video"
#   kind of way, but that's not relevant enough to be useful in this project. I realize this might
#   look different if I avoid running on uncompiled code, but I'd rather move on instead of testing
#   further.
var reset_past_this_point_position : Vector2 = Vector2 (
	-329.0,
	-1967.0
)

var move_rate : float = 5.0
var difference_between_initial_pos_and_reset_pos : float = (
	abs(reset_past_this_point_position.y + (initial_position.y - reset_past_this_point_position.y))
)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position = initial_position
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#position.y -= 3.0
	#print(position.y)
	#print(initial_position.y)
	#if position.y < reset_past_this_point_position.y: # +Y is down. The stripe should move upwards.
	#	position.y += difference_between_initial_pos_and_reset_pos
	#	pass
	
	# This node doesn't need to be have its position moved; There's a shader that will move the
	# visible texture within this node's clipping box and 
	pass
