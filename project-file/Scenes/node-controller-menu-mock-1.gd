extends Node

# WARNING: A LOT OF CODE IN THIS SCRIPT IS SELF-REFERENTIAL; IT'S BASICALLY VERY ROBUST AT THE
# TRADEOFF OF INTRODUCING A TON OF SPAGHETTI CODE.

# This just handles inputs from the player. I want a separate script handling input and in-scene
# stuff.

# Okay, I think how I want to handle this is by having everything 'main menu' related loaded
# alongside this scene, and for this script to know what default cursor position to use when
# entering towards or exiting towards a new menu page in this scene (probably with an array) or an
# enums system or something. I'll have to double-check that enums are what I think they are from 
# memory. They probably aren't.
#
# I think this menu is going to be much more manually-coded than the list select scene I made prior.

##TODO:
# - Add visual indication (animations) for what current cursor position is
# - Add buttin animation on confirm pressed
# - Make a submenu: Start (Probably just make this similar to Sonic 3's gamefile select)
# - Make a submenu: Options (Keep this simple; A few ideas: Volume sliders, fullscreen/windowed.
#     Then, find a way to save these settings.)
# - Make a 'Really exit this demo menu scene' popup when 'Exit' has been selected and confirmed.
# - Make a corner inputs indicator.

@export var _root_node : Node
var _previous_menu_screen = "none"

@export var _surmenu_path : String = "res://Scenes/_demo_level_select.tscn"
var _current_menu = "none"
@warning_ignore("narrowing_conversion")
var _cursor_pos : int = INF # This should be set in _ready()

# I don't think it's a good idea to make these arrays and dicts with @export in this case.
# In current design iteration, all of this should be explicitly-typed in this script in order to
# avoid any future guesswork; I should have exact control over what's available at all times.

# This is a name reference that can have a number reference for further streamlining and automation.
# Probably overkill, I'll find that out soon enough.
var _available_menu_names = [
	"_main_menu",
]
# This centralizes references to the menus and makes adding/maintenance easier.
# Accessed via "_root_node.get_node(_available_menu_nodes[key])".
# This makes me want to study getters and setters.
var _available_menu_nodes = {
	"_main_menu":"Layout_Main_Menu",
}
# This is a Dictionary; Counts from 0.
var _menu_layouts_available_cursor_positions = {
	"_main_menu":2, 
}
# Counts from 0. ALWAYS MAKE FIRSTMOST OPTION ZERO, THERE'S INTENTIONAL SLIGHT SPAGHETTI CODE HERE.
var _menu_layouts_default_starting_cursor_positions = {
	"_main_menu":0,
}




# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Make all menus hidden.
	for key in _available_menu_nodes:
		_root_node.get_node(_available_menu_nodes[key]).visible = false
		pass
	# Choose what menu to show into when loading the scene.
	if _previous_menu_screen == "none":
		_current_menu = _available_menu_names[0] # _main_menu
		_root_node.get_node(_available_menu_nodes[_current_menu]).visible = true
		var _new_cursor_pos : int = _menu_layouts_default_starting_cursor_positions[_current_menu]
		_set_cursor_position(_new_cursor_pos, true)
		print("Starting cursor position: ", _cursor_pos)
		pass
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("up"):
		_set_cursor_position(-1)
		print("New cursor position: ", _cursor_pos)
	
	if Input.is_action_just_pressed("down"):
		_set_cursor_position(+1)
		print("New cursor position: ", _cursor_pos)
	
	if Input.is_action_just_pressed("cancel"): get_tree().change_scene_to_file(_surmenu_path)
	
	if Input.is_action_pressed("quit"): get_tree().quit(1)
	pass

func _set_cursor_position(
	new_position : int,
	make_this_absolute_and_not_an_adjust_by_value : bool = false
	):
	# Adjust cursor by new_position amount; This is what would be expected during key navigation.
	if !make_this_absolute_and_not_an_adjust_by_value:
		# Make sure this won't go out of bounds
		if ((_cursor_pos + new_position) < 0):
			_cursor_pos = _menu_layouts_available_cursor_positions[_current_menu]
			pass
		elif ((_cursor_pos + new_position) > _menu_layouts_available_cursor_positions[_current_menu]):
			_cursor_pos = 0
			pass
		else:
			_cursor_pos += new_position
			pass
		pass
	else: # What this does is obvious.
		_cursor_pos = new_position
	pass
