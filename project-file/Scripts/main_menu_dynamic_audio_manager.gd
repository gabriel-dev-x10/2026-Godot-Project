extends Node
## NOTE: This is responsible for handling audio in this scene, and for easing audio volume amount.
##   I'm not sure how smart it is to start using Dictionaries for everything. It's more explicitly-
##   written, but it's way harder to scale this quickly without human error if I want modifications.
##
## Thankfully, I think I did a good enough job planning ahead that this script won't need to scale
##   much bigger than this.

## Used in _handle_audio_easing.
@export var _ease_amt : float = 0.85
## Used in _handle_audio_easing.
@export var _ease_exp : float = 2.5

#region - Music tracks nodepaths
@onready var music_menu_screen_main_variant : Node = get_node(
	"../Music_Tracks/Music_Main_Theme"
	)
@onready var music_menu_screen_saves_variant : Node = get_node(
		"../Music_Tracks/Music_Saves_Theme"
		)
@onready var music_menu_screen_options_variant : Node = get_node(
	"../Music_Tracks/Music_Options_Theme"
	)
#endregion

#region - Audio information tracking internal-only dictionaries
## NOTE:
##   These dictionaries are changed via _set_desired_volume_with_ease to prevent human error.
#
# Dictionary stores the value that variables have, NOT a live link to variables.
#   I needed to add "@onready" to the start of this declaration, otherwise keys produce <null>.
@onready var _main_menu_tracks : Dictionary = {
	"main": music_menu_screen_main_variant,
	"saves": music_menu_screen_saves_variant,
	"options": music_menu_screen_options_variant,
}
# BUG: This was a bad idea. Moving on. # Keeps track of what current decibel values are.
#@onready var _main_menu_volumes_decibel : Dictionary = {
#	"main": _main_menu_tracks["main"].volume_db,
#	"saves": _main_menu_tracks["saves"].volume_db,
#	"options": _main_menu_tracks["options"].volume_db,
#}
# Used in easing functions to choose where to adjust volume to. See _handle_audio_easing().
@onready var _main_menu_volumes_desired_value : Dictionary = {
	"main": -80.0,
	"saves": -80.0,
	"options": -80.0,
}
# Used to figure out if the relevant function should even be easing at all to save resources.
@onready var _main_menu_volumes_is_easing_flags : Dictionary = {
	"main": false,
	"saves": false,
	"options": false,
}
#endregion





## Sets starting volume to -80.0db, and plays all tracks so that master controller mask transitions.
func _ready() -> void:
	# Start playing every track, and have them be silent.
	for key in _main_menu_tracks:
		# The way Dictionary value types work are stopping me from setting.
		# I'll need to reference the nodepaths dictionary directly.
		# WARNING: Don't switch these two steps around.
		_main_menu_tracks[key].volume_db = -80.0
		_main_menu_tracks[key].playing = true
		pass
	# The main menu mock 1 controller script is responsible for starting/stopping music.
	# End of _ready().
	pass


## This might be the simplest function that written in a very long time.
func _process(_delta: float) -> void:
	_handle_audio_easing()
	# End of _process().
	pass


## Automatic function. Use _set_desired_ease() to enable relevant easing flag.
func _handle_audio_easing():
	for key in _main_menu_volumes_is_easing_flags:
		if _main_menu_volumes_is_easing_flags[key] == true:
			# Easing equation: A=A(B-A)*((1-_ease_amt)**_ease_exp)
			_main_menu_tracks[key].volume_db += (
				_main_menu_volumes_desired_value[key]
				- _main_menu_tracks[key].volume_db
			) * (
				(1-_ease_amt)**_ease_exp
			)
			# Disable easing flag if script is within a specific threshold, and set value to desired
			var _remaining_distance = _main_menu_tracks[key].volume_db - (
				_main_menu_volumes_desired_value[key]
				- _main_menu_tracks[key].volume_db
				)
			if _remaining_distance <= 0.1: # Remember, this value is decibels [-80.0, 24.0] (float).
				_main_menu_volumes_is_easing_flags[key] = false
				_main_menu_tracks[key].volume_db = _main_menu_volumes_desired_value[key]
				pass
			# End of if statement (where the easing math and setting takes place).
			pass
		# End of for statement that checks all music tracks easing states.)
		pass
	# End of _handle_audio_easing().
	pass


## This function is only designed around letting master controller script call functions in it.
func _set_desired_volume_with_ease(_target_key_name : String, _target_key_volume_level: float):
	_main_menu_volumes_is_easing_flags[_target_key_name] = true
	_main_menu_volumes_desired_value[_target_key_name] = _target_key_volume_level
	pass


## WARNING: CURRENTLY UNUSED! Set this manually and disable easing flags.
func _forcefully_set_current_volume(_target_key_name : String, _target_key_volume_level : float):
	printerr("main_menu_dynamic_audio_manager.gd()_forcefully_set_current_volume:
		This function is empty! Come back in here and decide how this should work.")
	pass
