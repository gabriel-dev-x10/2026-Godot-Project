extends Node
## WARNING: A LOT OF CODE IN THIS SCRIPT IS SELF-REFERENTIAL; IT'S BASICALLY VERY ROBUST AT THE
##   TRADEOFF OF INTRODUCING A SLIGHT AMOUNT OF SPAGHETTI CODE. READ THIS SCRIPT BEFORE MAKING
##   CHANGES.
##
## NOTE: This script handles inputs from the player, and either directly decides what to do about 
##   it, or references outher nodes' scripts in this scene to have them handle their own snippets on
##   what to do. I want a separate script handling input and in-scene stuff.
##
## Personal notes from when I started working on this; You can skip this part:
## Okay, I think how I want to handle this is by having everything 'main menu' related loaded
##   alongside this scene, and for this script to know what default cursor position to use when
##   entering towards or exiting towards a new menu page in this scene (probably with an array) or
##   an enums system or something. I'll have to double-check that enums are what I think they are
##   from memory. They probably aren't. (Spoiler alert from my cleaning round: I didn't use enums)

## TODO:
## - (Done) Add visual indication (animations) for what current cursor position is
## - Add buttin animation on confirm pressed
## - (Done) Make a submenu: Start (Probably just make this similar to Sonic 3's gamefile select)
## - (Half-done) Make a submenu: Options (Keep this simple; A few ideas: Volume sliders,
##     fullscreen/windowed. Then, find a way to save these settings.)
## - Make a 'Really exit this demo menu scene' popup when 'Exit' has been selected and confirmed.
## - Make a corner inputs indicator.
##
## Weird that I put as much work into learning basic setup and still haven't done half of my initial
##   features list. I can't tell if that's funny or sad. These should at least complete a lot faster
##   once I'm done with this cleaning round.

# The todo and warning notes at the very top don't register properly in NeoVim if below variable
#   is wrapped in a #region section.
@warning_ignore("unused_private_class_variable")
var _dummy_variable_that_was_never_designed_to_do_anything

#region - Sound Effects
@export var sound_effect_bad_option : Node
@export var sound_effect_navigate : Node
#endregion

#region - General UX info tracking variables
## A reference to the toymost node in-scene so that I can reference other nodes with dicts.
@export var _root_node: Node
## Used to understand if script should initialize in _ready. Seems like an outdated idea.
var _previous_menu_screen: String = "none"
## This is just meant to have a place to quit to when trying to leave; Sends user out of scope.
@export var _surmenu_path: String = "res://Scenes/prototype_list_select.tscn"
## Used alongside _cursor_pos to decide what to do when on a specific screen.
var _current_menu: String = "none"
## Used to internally keep track of which UI element the user is on; Used throughout this script.
var _cursor_pos: int = -999 # This will be set in _ready()
#endregion

#region - Manager script nodes
## This script uses reference to save/load data in their script, then pull loaded date into here.
@onready var savedata_manager: Node = get_node(
	"../Localscope_Savedata_Manager"
	)
## This script will tell music manager script to ease audio volume levels up/down between screens.
@onready var music_manager: Node = get_node(
	"../Dynamic_Audio_Manager"
	)
#endregion

#region - Generic application node references (Only uses nodes in this menu scene)
## Used to grab focus from the volume sliders in the options menu; I can't "ungrab" UI nodes' focus.
@export var dummy_ui_slider: Node #= get_node(
#	"../Generic_Scene_Nodes/Dummy_Slider"
#	) # I'm letting Godot handle UI focus for sliders instead of animating them myself; See docs.
# Main menu referenced nodes
@onready var label_main_menu_start: Node = get_node("../Layout_Main_Menu/START")
@onready var label_main_menu_options: Node = get_node("../Layout_Main_Menu/OPTIONS")
@onready var label_main_menu_exit: Node = get_node("../Layout_Main_Menu/EXIT")
# Save files menu referenced nodes 
@onready var label_saves_menu_delete: Node = get_node("../Layout_Save_Select_Menu/Delete")
@onready var label_saves_menu_bar: Node = get_node("../Layout_Save_Select_Menu/Separator-Bar")
@onready var label_saves_menu_return: Node = get_node("../Layout_Save_Select_Menu/Return")
@onready var label_saves_menu_file_1: Node = get_node("../Layout_Save_Select_Menu/File_1")
@onready var label_saves_menu_file_2: Node = get_node("../Layout_Save_Select_Menu/File_2")
@onready var label_saves_menu_file_3: Node = get_node("../Layout_Save_Select_Menu/File_3")
# Options menu referenced nodes
@onready var slider_options_menu_volume_slider_master: Node = get_node(
	"../Layout_Options_Menu/Volume_Slider_Master/HSlider"
	)
@onready var slider_options_menu_volume_slider_music: Node = get_node(
	"../Layout_Options_Menu/Volume_Slider_Music/HSlider"
	)
@onready var slider_options_menu_volume_slider_sound_effects: Node = get_node(
	"../Layout_Options_Menu/Volume_Slider_Sound_Effects/HSlider"
	)
@onready var label_options_menu_reset: Node = get_node(
	"../Layout_Options_Menu/HBoxContainer/RESET"
	)
@onready var label_options_menu_back: Node = get_node(
	"../Layout_Options_Menu/HBoxContainer/BACK"
	)
# These are all supposed to have private variables stylings, but I don't care to try vim right now.
#endregion

#region - Menu screen information; Decides handling _cursor_pos, and in-scene referenced names.
## NOTE:
## I don't think it's a good idea to make these arrays and dicts with @export in this case.
##   In current design iteration, all of this should be explicitly-typed in this script in order to
##   avoid any future guesswork from tweaking values in-editor; I should have exact control and 
##   knowledge over what's available at all times.

## This is a name reference that can have a number reference for further streamlining and automation.
## Probably overkill, but this also prevents user error on my part while working in the weeds.
var _available_menu_names = [
	"_main_menu",
	"_save_select_menu",
	"_options_menu",
]
## This centralizes references to the menus and makes adding/maintenance easier.
## Accessed via "_root_node.get_node(_available_menu_nodes[key])".
var _available_menu_nodes = {
	"_main_menu": "Layout_Main_Menu",
	"_save_select_menu": "Layout_Save_Select_Menu",
	"_options_menu": "Layout_Options_Menu",
}
## Used to note if cursor needs to wark to first/last position when not explicit setting myself.
var _menu_layouts_available_cursor_positions = {
	"_main_menu": 2,
	"_save_select_menu": 4,
	"_options_menu": 5,
}
## Used to decide where to set _cursor_pos when changing menus.
var _menu_layouts_default_starting_cursor_positions = {
	"_main_menu": 0,
	"_save_select_menu": 2,
	"_options_menu": 0,
}
#endregion





## Called when the node enters the scene tree for the first time. These are run top-to-bottom.
func _ready() -> void:
	# Load audio volume settings information.
	savedata_manager.load_savedata()
	# Make all menus hidden.
	for key in _available_menu_nodes:
		_root_node.get_node(_available_menu_nodes[key]).visible = false
		pass
	# Ease into the main theme when the scene loads. All tracks start muted in music manager script.
	music_manager._set_desired_volume_with_ease("main", 0.0) # Default. Decibel range: [-80.0, 24.0]
	# Choose what menu to show when loading the scene, and set the cursor position.
	if _previous_menu_screen == "none":
		# Have script understand what menu to start on; Used for internal UX design.
		_current_menu = _available_menu_names[0] # "_main_menu", used for _available_menu_names.
		# Show the menu screen layout.
		_root_node.get_node(_available_menu_nodes[_current_menu]).visible = true
		# Decide what starting cursor position to use.
		var _new_cursor_pos : int = _menu_layouts_default_starting_cursor_positions[_current_menu]
		_set_cursor_position(_new_cursor_pos, true)
		# Manually give end-user visual feedback on what UX option is currently selected (see above)
		label_main_menu_start.is_hovered = true
		pass
	# Move the labels that are in the saves select menu to the right for extra visual flare.
	for shawarmas in 1:
		# It looks cooler for these items to scroll in from the side when selecting saves.
		var _x = -349
		label_saves_menu_delete._update_position_info(Vector2(-_x, 0.0))
		label_saves_menu_bar._update_position_info(Vector2(-_x, 0.0))
		label_saves_menu_return._update_position_info(Vector2(-_x, 0.0))
		label_saves_menu_file_1._update_position_info(Vector2(-_x, 0.0))
		label_saves_menu_file_2._update_position_info(Vector2(-_x, 0.0))
		label_saves_menu_file_3._update_position_info(Vector2(-_x, 0.0))
		pass
	# End of _ready().
	pass


## Called every frame. '_delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("confirm"):
		_press_the_button_at_current_selection(_cursor_pos)
		pass
	
	if Input.is_action_just_pressed("up"):
		_navigation_handler("up")
	
	if Input.is_action_just_pressed("down"):
		_navigation_handler("down")
	
	if Input.is_action_just_pressed("left"):
		_navigation_handler("left")
		pass
	
	if Input.is_action_just_pressed("right"):
		_navigation_handler("right")
		pass
	
	if Input.is_action_just_pressed("cancel"):
		_press_cancel_for_current_screen(_current_menu)
	
	if Input.is_action_pressed("quit"):
		get_tree().quit(1)
	# End of _process().
	pass


## Can either adjust cursor by n amount, or set a specific value.
func _set_cursor_position( # -> void:
		new_position : int,
		make_this_absolute_and_not_an_adjust_by_value : bool = false
	) -> void:
	# Adjust cursor by new_position amount; TUsed if I'm not doing explicit setting during navi.
	if !make_this_absolute_and_not_an_adjust_by_value:
		# Makes sure _cursor_pos won't go out of bounds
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
	# What this does is obvious.
	else:
		_cursor_pos = new_position
	# End of _set_cursor_position()
	pass


## Manage _cursor_pos updating when using WASD/Arrow keys, and calls animation handler function.
func _navigation_handler( # -> void:
		_movement_keyword : String,
		_function_current_menu : String = _current_menu
	) -> void:
	match _function_current_menu:
		"_main_menu":
			match _movement_keyword:
				"up":
					_set_cursor_position(-1)
					sound_effect_navigate.playing = true
					pass
				"down":
					_set_cursor_position(+1)
					sound_effect_navigate.playing = true
					pass
				"left":
					pass
				"right":
					pass
				_:
					pass
			_handler_for_buttons_at_current_selection(_cursor_pos)
			pass
		"_save_select_menu":
			match _movement_keyword:
				"up":
					match _cursor_pos:
						1:
							_set_cursor_position(0, true)
							sound_effect_navigate.playing = true
				"down":
					match _cursor_pos:
						0:
							_set_cursor_position(1, true)
							sound_effect_navigate.playing = true
				"left":
					match _cursor_pos:
						2:
							_set_cursor_position(0, true)
							sound_effect_navigate.playing = true
						3, 4:
							_set_cursor_position(-1)
							sound_effect_navigate.playing = true
							pass
					pass
				"right":
					match _cursor_pos:
						0, 1:
							_set_cursor_position(2, true)
							sound_effect_navigate.playing = true
						2, 3:
							_set_cursor_position(+1)
							sound_effect_navigate.playing = true
					pass
				_:
					pass
			_handler_for_buttons_at_current_selection(_cursor_pos)
			pass
		"_options_menu":
			match _movement_keyword:
				"up":
					match _cursor_pos:
						# Music slider - NOT Master!
						1:
							_set_cursor_position(-1)
							slider_options_menu_volume_slider_master._is_this_node_active = true
							slider_options_menu_volume_slider_music._is_this_node_active = false
							sound_effect_navigate.playing = true
							pass
						# Sounds slider
						2:
							_set_cursor_position(-1)
							slider_options_menu_volume_slider_music._is_this_node_active = true
							slider_options_menu_volume_slider_sound_effects._is_this_node_active = (
								false
								)
							sound_effect_navigate.playing = true
							#slider_options_menu_volume_slider_master._is_this_node_active = false
							pass
						3:
							slider_options_menu_volume_slider_sound_effects._is_this_node_active = (
								true
								)
							sound_effect_navigate.playing = true
							_set_cursor_position(-1)
						4:
							slider_options_menu_volume_slider_sound_effects._is_this_node_active = (
								true
								)
							sound_effect_navigate.playing = true
							_set_cursor_position(2, true)
					pass
				"down":
					match _cursor_pos:
						# Master slider
						0:
							slider_options_menu_volume_slider_master._is_this_node_active = false
							slider_options_menu_volume_slider_music._is_this_node_active = true
							_set_cursor_position(+1)
							sound_effect_navigate.playing = true
						# Music slider
						1:
							slider_options_menu_volume_slider_music._is_this_node_active = false
							slider_options_menu_volume_slider_sound_effects._is_this_node_active = (
								true
								)
							_set_cursor_position(+1)
							sound_effect_navigate.playing = true
						# Sounds slider
						2:
							slider_options_menu_volume_slider_sound_effects._is_this_node_active = (
								false
								)
							_set_cursor_position(+1)
							sound_effect_navigate.playing = true
							dummy_ui_slider.grab_focus()
					pass
				"left":
					match _cursor_pos:
						4:
							_set_cursor_position(3, true)
							sound_effect_navigate.playing = true
					pass
				"right":
					match _cursor_pos:
						3:
							_set_cursor_position(4, true)
							sound_effect_navigate.playing = true
					pass
				_:
					pass
			_handler_for_buttons_at_current_selection(_cursor_pos)
			pass
		_:
			printerr("[node-controller-menu-mock-1.gd]_navigation_handler()
			catch case: 'match' needs an extra menu identifier before you can navigate this menu!
			Here's what this function got for '_current_menu': ", _current_menu)
			pass
	# End of _navigation_handler().
	pass


## This is effectively a slower hash table that focuses on different behaviours on input.
func _press_the_button_at_current_selection(_cursor_pos_at_time_of_selection : int) -> void:
	# I'm expecting anyone else reading this linearly to already know what's going on by now.
	# For match statement, see to _available_menu_names.
	match _current_menu:
		"_main_menu":
			match _cursor_pos:
				0:
					# Start
					_root_node.get_node(_available_menu_nodes[_current_menu]).visible = false
					_current_menu = _available_menu_names[1] # _save_select_menu
					_root_node.get_node(_available_menu_nodes[_current_menu]).visible = true
					var _new_cursor_pos : int = (
						_menu_layouts_default_starting_cursor_positions[_current_menu]
						)
					_set_cursor_position(_new_cursor_pos, true)
					_handler_for_buttons_at_current_selection(_cursor_pos)
					music_manager._set_desired_volume_with_ease("main", -80.0)
					music_manager._set_desired_volume_with_ease("saves", 0.0)
					pass
				1:
					# Options
					_root_node.get_node(_available_menu_nodes[_current_menu]).visible = false
					_current_menu = _available_menu_names[2] # _options_menu
					_root_node.get_node(_available_menu_nodes[_current_menu]).visible = true
					var _new_cursor_pos : int = (
						_menu_layouts_default_starting_cursor_positions[_current_menu]
						)
					_set_cursor_position(_new_cursor_pos, true)
					_handler_for_buttons_at_current_selection(_cursor_pos)
					label_main_menu_start.is_hovered = false
					label_main_menu_options.is_hovered = true
					label_main_menu_exit.is_hovered = false
					slider_options_menu_volume_slider_master._is_this_node_active = true
					music_manager._set_desired_volume_with_ease("main", -80.0)
					music_manager._set_desired_volume_with_ease("options", 0.0)
					pass
				2:
					# Exit
					#get_tree().quit(0)
					_press_cancel_for_current_screen(_current_menu)
					pass
				_:
					printerr("[node-controller-menu-mock-1.gd]
					_press_the_button_at_current_selection()
					catch case: You've just tried to confirm on a key that this script isn't able
					to see! This mapping is used to identify what to do for this scene; Add more
					to continue.
					Here's what this function got for '_current_menu': ", _current_menu, "
					Here's what this function got for '_cursor_pos': ", _cursor_pos)
			pass
		"_save_select_menu":
			match _cursor_pos:
				0:
					# Delete mode toggle
					sound_effect_bad_option.playing = true
					pass
				1:
					# Return button
					_press_cancel_for_current_screen(_current_menu)
					pass
				2:
					# Save file 1
					sound_effect_bad_option.playing = true
					pass
				3:
					# Save file 2
					sound_effect_bad_option.playing = true
					pass
				4:
					# Save file 3
					sound_effect_bad_option.playing = true
					pass
			pass
		"_options_menu":
			match _cursor_pos:
				0, 1, 2:
					# These are HSliders for Master, Music, Sounds audio buses - don't do anything.
					pass
				3:
					# "Reset" button for _options_menu. Pressing will reset saves file for volume.
					savedata_manager.save_a_default_file() # Maybe I should compartmentalize data.
					savedata_manager.load_savedata()
					slider_options_menu_volume_slider_master.current_value = (
						savedata_manager.current_save_data_dictionary["_setting_volume_master"]
					)
					slider_options_menu_volume_slider_music.current_value = (
						savedata_manager.current_save_data_dictionary["_setting_volume_music"]
					)
					slider_options_menu_volume_slider_sound_effects.current_value = (
						savedata_manager.current_save_data_dictionary[
							"_setting_volume_sound_effects"
							]
					)
					pass
				4:
					# "Back" button for _options_menu. Send the user back to the main menu screen.
					_root_node.get_node(_available_menu_nodes[_current_menu]).visible = false
					_current_menu = _available_menu_names[0] # _main_menu
					_root_node.get_node(_available_menu_nodes[_current_menu]).visible = true
					#var _new_cursor_pos : int = (
					#	_menu_layouts_default_starting_cursor_positions[_current_menu]
					#	)
					#_set_cursor_position(_new_cursor_pos, true)
					# I'm going to set this to where the options button is instead.
					_set_cursor_position(1, true)
					slider_options_menu_volume_slider_master._is_this_node_active = false
					slider_options_menu_volume_slider_music._is_this_node_active = false
					slider_options_menu_volume_slider_sound_effects._is_this_node_active = false
					music_manager._set_desired_volume_with_ease("options", -80.0)
					music_manager._set_desired_volume_with_ease("main", 0.0)
					pass
			pass
		_:
			printerr("[node-controller-menu-mock-1.gd]_press_the_button_at_current_selection()
			catch case: 'match' needs an extra menu identifier before you can press confirm key!
			Here's what this function got for '_current_menu': ", _current_menu)
			pass
	# End of _press_the_button_at_current_selection().
	pass


## Manage what happens when the back button is pressed depending on current screen.
func _press_cancel_for_current_screen(_current_menu_screen : String) -> void:
	# See _available_menu_names.
	match _current_menu_screen:
		"_main_menu":
			get_tree().change_scene_to_file(_surmenu_path)
			pass
		"_save_select_menu":
			_root_node.get_node(_available_menu_nodes[_current_menu]).visible = false
			_current_menu = _available_menu_names[0] # _main_menu
			_root_node.get_node(_available_menu_nodes[_current_menu]).visible = true
			var _new_cursor_pos : int = (
				_menu_layouts_default_starting_cursor_positions[_current_menu]
				)
			_set_cursor_position(_new_cursor_pos, true)
			music_manager._set_desired_volume_with_ease("saves", -80.0)
			music_manager._set_desired_volume_with_ease("main", 0.0)
			# I want this to be **after** main menu layout is visible.
			for shawarmas in 1:
				# It looks cooler for these items to scroll in from the side when selecting saves.
				var _x = -349
				label_saves_menu_delete._update_position_info(Vector2(-_x, 0.0))
				label_saves_menu_bar._update_position_info(Vector2(-_x, 0.0))
				label_saves_menu_return._update_position_info(Vector2(-_x, 0.0))
				label_saves_menu_file_1._update_position_info(Vector2(-_x, 0.0))
				label_saves_menu_file_2._update_position_info(Vector2(-_x, 0.0))
				label_saves_menu_file_3._update_position_info(Vector2(-_x, 0.0))
			pass
		"_options_menu":
			_root_node.get_node(_available_menu_nodes[_current_menu]).visible = false
			_current_menu = _available_menu_names[0] # _main_menu
			_root_node.get_node(_available_menu_nodes[_current_menu]).visible = true
			var _new_cursor_pos : int = (
				_menu_layouts_default_starting_cursor_positions[_current_menu]
				)
			# I'm manually setting this to where I'm expecting the "Options" button to be.
			_set_cursor_position(1, true)
			slider_options_menu_volume_slider_master._is_this_node_active = false
			slider_options_menu_volume_slider_music._is_this_node_active = false
			slider_options_menu_volume_slider_sound_effects._is_this_node_active = false
			music_manager._set_desired_volume_with_ease("options", -80.0)
			music_manager._set_desired_volume_with_ease("main", 0.0)
			pass
		_:
			printerr("[node-controller-menu-mock-1.gd]_press_cancel_for_current_screen()
			catch case: You pressed the back button, but there isn't a mapping for expected
			behaviour for the current screen! Add something in this match statement to continue!")
			pass
	# End of _press_cancel_for_current_screen().
	pass


## This primarily handles visual updates; The structuring here mirrors _navigation_handler().
func _handler_for_buttons_at_current_selection(_cursor_pos_at_time_of_selection : int) -> void:
	# See _available_menu_names.
	match _current_menu:
		"_main_menu":
			match _cursor_pos:
				0:
					# Start
					#print("Start hovered.")
					# This script can select label nodes! References to 'read_test' has been deleted
					label_main_menu_start.is_hovered = true
					label_main_menu_options.is_hovered = false
					label_main_menu_exit.is_hovered = false
					pass
				1:
					# Options
					#print("Options hovered.")
					label_main_menu_start.is_hovered = false
					label_main_menu_options.is_hovered =  true
					label_main_menu_exit.is_hovered = false
					pass
				2:
					# Exit
					#print("Exit hovered.")
					label_main_menu_start.is_hovered = false
					label_main_menu_options.is_hovered = false
					label_main_menu_exit.is_hovered = true
					pass
				_:
					printerr("[node-controller-menu-mock-1.gd]
					_handler_for_buttons_at_current_selection()
					catch case: You've just tried to use this animation handler function while the
					cursor is hovering an item that this function thinks doesn't exist. This mapping
					is used to understand how to handle one of or multiple animations in the main
					menu by telling the labels what state this manager script wants them to be in,
					which allows labels to manage their own lerping in order to avoid stuttery
					animations (the labels have their own scripts that automate easing in/out of
					position for the images inside of them).
					
					Here's what this function got for '_current_menu': ", _current_menu, "
					Here's what this function got for '_cursor_pos': ", _cursor_pos)
			pass
		"_save_select_menu":
			match _cursor_pos:
				0:
					var _x = -349
					label_saves_menu_delete._update_position_info(Vector2(-_x, -20.0))
					label_saves_menu_bar._update_position_info(Vector2(-_x, 2.0))
					label_saves_menu_return._update_position_info(Vector2(-_x, 0.0))
					label_saves_menu_file_1._update_position_info(Vector2(-_x, 0.0))
					label_saves_menu_file_2._update_position_info(Vector2(-_x, 0.0))
					label_saves_menu_file_3._update_position_info(Vector2(-_x, 0.0))
					pass
				1:
					var _x = -349
					label_saves_menu_delete._update_position_info(Vector2(-_x, 0.0))
					label_saves_menu_bar._update_position_info(Vector2(-_x, -2.0))
					label_saves_menu_return._update_position_info(Vector2(-_x, 20.0))
					label_saves_menu_file_1._update_position_info(Vector2(-_x, 0.0))
					label_saves_menu_file_2._update_position_info(Vector2(-_x, 0.0))
					label_saves_menu_file_3._update_position_info(Vector2(-_x, 0.0))
					pass
				2:
					# Make offset equal to zero here.
					# I *could* make an event listener pattern, but I'd rather just tell every
					# single node what to do instead while having those nodes handle positional
					# easing via their node's scripts.
					label_saves_menu_delete._update_position_info(Vector2(0.0, 0.0))
					label_saves_menu_bar._update_position_info(Vector2(0.0, 0.0))
					label_saves_menu_return._update_position_info(Vector2(0.0, 0.0))
					label_saves_menu_file_1._update_position_info(Vector2(0.0, 0.0))
					label_saves_menu_file_1._start_bounce_animation(8.0, "Down")
					label_saves_menu_file_2._update_position_info(Vector2(0.0, 0.0))
					label_saves_menu_file_3._update_position_info(Vector2(0.0, 0.0))
					pass
				3:
					var _x = -349
					label_saves_menu_delete._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_bar._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_return._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_file_1._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_file_2._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_file_2._start_bounce_animation(8.0, "Down")
					label_saves_menu_file_3._update_position_info(Vector2(_x, 0.0))
					pass
				4:
					var _x = -(2*349)
					label_saves_menu_delete._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_bar._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_return._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_file_1._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_file_2._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_file_3._update_position_info(Vector2(_x, 0.0))
					label_saves_menu_file_3._start_bounce_animation(8.0, "Down")
					pass
			pass
		"_options_menu":
			match _cursor_pos:
				0, 1, 2:
					# These are Hbar sliders; These sholud do nothing.
					label_options_menu_reset.is_hovered = false
					label_options_menu_back.is_hovered = false
					if _cursor_pos == 0:
						slider_options_menu_volume_slider_master.grab_focus()
					elif _cursor_pos == 1:
						slider_options_menu_volume_slider_music.grab_focus()
					elif _cursor_pos == 2:
						slider_options_menu_volume_slider_sound_effects.grab_focus()
					pass
				3:
					# "Reset" button (label) animation
					label_options_menu_reset.is_hovered = true
					label_options_menu_back.is_hovered = false
					pass
				4:
					# "Back" button (label) animation
					label_options_menu_reset.is_hovered = false
					label_options_menu_back.is_hovered = true
					pass
				_:
					printerr("[node-controller-menu-mock-1.gd]
						_handler_for_buttons_at_current_selection()
					catch case: this function is being called, but there's cursor positions that
					are yet to be accounted for! If you're sure you don't want an animation here,
					please add a blank 'pass' call for the current cursor position into this match
					(switch conditional) statement.
					
						_cursor_pos: ", _cursor_pos
					)
					pass
			pass
		_:
			printerr("[node-controller-menu-mock-1.gd]_handler_for_buttons_at_current_selection()
			catch case: 'match' needs an extra menu identifier before this script can handle
			animations for this menu!
			Here's what this function got for '_current_menu': ", _current_menu)
			pass
	# End of _handler_for_buttons_at_current_selection().
	pass
