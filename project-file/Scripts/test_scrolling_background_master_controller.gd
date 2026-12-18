extends Node

# This just handles inputs from the player. I want a separate script handling input and in-scene
# stuff.

# It would be a nice easter egg if I could have background texture's UV movement follow the
# direction that my gamepad controller's left joystick is pointed at.

@export var _surmenu_path : String = "res://Scenes/prototype_list_select.tscn"





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("cancel"): get_tree().change_scene_to_file(_surmenu_path)
	
	if Input.is_action_pressed("quit"): get_tree().quit(1)
	pass
