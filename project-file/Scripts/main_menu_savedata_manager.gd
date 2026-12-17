extends Node
## NOTE: This is a manager script that should [bold]only[/bold] be used in the main menu.
##
## DO NOT INCLUDE SAVEFILE DATA IN THIS SCRIPT WITHOUT DESIGNING AROUND LIMITATIONS;
## SCRIPT IS CURRENTLY [bold]ONLY[/bold] BEING USED FOR OPTIONS DATA, AND WOULD DELETE SAVES
## WHEN MAKING A NEW FILE!
##
## This script handles easing the volume when changing submenus in order to make transitions less
## jarring, so to improve game quality feel.
##
## If I want to make something like this again, I'll need to add extra structuring inside my
## project container.

# I was going to compartmentalize local savedata managers by what savefile they should manage
# (Like one file for level/checkpoint_ID, another for save files, another for options, etc), but I
# simply got very lazy and very unwilling to run into a potential roadblock from unexpected
# complexity. If I change my mind later, I can always rework this.

## Use .dat to mark it as a generic data file as opposed to text. Functions the same here.
var _save_filepath: String = "user://savedata-sonic-menu-audio.dat"
var _user_wants_to_reset_file: bool = false # Overwrites file with defaults if user wants to reset

#region - Initializer varables - This script seems to need themin order to work.
## This marker is used to decide if save variables need to update. If so replace data with defealts.
## (This needs to be changed with a better system at some point if this project becomes bigger)
var _save_file_version: String = "alpha_01"
# BUG: These three var aren't even referenced as far as I know. Dictionaries capture info fine.
## See whatever I named music slider script(s) as. I'll probably forget to make this comment good.
@export var _savedata_audio_bus_master: float
## See _savedata_audio_bus_master in this script.
@export var _savedata_audio_bus_music: float
## See _savedata_audio_bus_master in this script.
@export var _savedata_audio_bus_sound_effects: float
#endregion

#region - Save file information - Only reference _current_save_data_dictionary externally!
## NOTE:
##   The Dictionary '_default_save_data_dictionary' makes up the defaults for what's currently
##   expected for this project; If it ever changes (it probably will), var _save_file_version will
##   be changed, and I'll HOPEFULLY remember to actually make a comparison check for outdated files.
##
##   The Dictionary '_current_save_data_dictionary' is what is actively being used during runtime;
##   Unless there's a call to reset save data, this latter dictionary will be the only one that's
##   referenced for reading/writing the external-to-this-project-container user:// file, and the
##   only one used when another script wants to set data when referencing save data. It's the safety
##   check to make sure I always know what I'm doing such that I don't accidentally overwrite saves
##   from another script while working.

## NOTE:
#    These are the defaults for what's currently expected for this project.
#  If there's already a valid save file, this Dictionary will be overwritten.
#  This needs to be set of type Variant to work with this save/load method; In practice this should
#  functionally and exclusively be used as a Dictionary.

var current_save_data_dictionary : Variant = {
	"_save_file_version": _save_file_version,
	"_setting_volume_master": _savedata_audio_bus_master,
	"_setting_volume_music": _savedata_audio_bus_music,
	"_setting_volume_sound_effects": _savedata_audio_bus_sound_effects,
}
var _default_save_data_dictionary : Variant = {
	"_save_file_version": _save_file_version,
	"_setting_volume_master": 0.8, # Scales range [0.0, 1.0]
	"_setting_volume_music": 0.8, # Scales range [0.0, 1.0]
	"_setting_volume_sound_effects": 0.8, # Scales range [0.0, 1.0]
}
#endregion





## Prepares to load a save file, if one doesn't need to be created, and that versions match.
## NOTE: Here's what is currently handled by this script.
##   - Savefile version, in case I need to add more options to the save files.
##   - Options savedata:
##     - Music volume (Master)
##     - Music volume (BGM/Music)
##     - Music volume (SFX/Sound Effects)
func _ready() -> void:
	if _user_wants_to_reset_file:
		save_a_default_file()
		pass
	# BUG: I just realized, this elif statement doesn't even make sense. I need a file to compare
	# against, which should already exist at this point. Thankfully, I don't need to think about
	# this condition yet.
	elif _save_file_version != "alpha-01":
		# Overwrite the file with defaults. I should make a better system if this project gets big.
		printerr("menu_main_savedata_manager.gd: _ready():
			You need to add functionality for different saves!
			Doing nothing.")
		pass
	else:
		if FileAccess.file_exists(_save_filepath):
			load_savedata()
		else:
			save_a_default_file()
		pass
	pass


## Save default data; Called if the game doesn't detect a save file.
func save_a_default_file() -> void:
	var _default_savedata : Variant = _default_save_data_dictionary
	# Open data stream.
	var _working_file := FileAccess.open(_save_filepath, FileAccess.WRITE)
	# If file failed to write or read, inform user and quit.
	if !_working_file:
		printerr("_demo_save_load_test.gd: _save_a_default_file():
		Couldn't open the newly-created save file! It probably either failed
		to write (save), oc failed to read (load).
		
		Quitting now.")
		get_tree().quit(1) # Quit, reporting error
		pass
	# Stores Variant (dictionary)
	_working_file.store_var(_default_savedata)
	# Close data stream.
	_working_file.close()
	pass


## Save currently held data. See this script's _ready() notes to see what is handled.
func save_savedata() -> void:
	var _unsaved_data : Variant = current_save_data_dictionary
	# Open data stream.
	var _working_file := FileAccess.open(_save_filepath, FileAccess.WRITE)
	if !_working_file:
		printerr("_demo_save_load_test.gd: _save_a_default_file()
		Couldn't open the newly-created save file! It probably either failed
		to write (save), oc faired to read (load).
		
		Quitting now.")
		get_tree().quit(1) # Quit, reporting error.
		pass
	#_working_file.store_string(JSON.stringify(data, "\t"))
	_working_file.store_var(_unsaved_data)
	# Close data stream.
	_working_file.close()
	pass


## Change currently held data to reflect what's in save file. See _ready for handled information.
func load_savedata() -> void:
	if FileAccess.file_exists(_save_filepath):
		# Open data stream; Get the text from the file.
		var _working_file := FileAccess.open(_save_filepath, FileAccess.READ)
		# Gets extracted text from file to be sanitized.
		var _loaded_savedata : Variant = _working_file.get_var()
		# Close data stream.
		_working_file.close()
		# Interprets the text in the file, and checks if it's of type Dictionary for basic security.
		if typeof(_loaded_savedata) != TYPE_DICTIONARY:
			printerr("_demu_save_load_test.gd_load():
			Save file isn't storing a dictionary! I refuse to do data sanitization.
			
			Quiting now.")
			get_tree().quit(1) # Exit reporting error.
			pass
		# Assign all relevant data so that the script that called _load() can use info.
		current_save_data_dictionary["_save_file_version"] = (
			_loaded_savedata["_save_file_version"]
		)
		current_save_data_dictionary["_setting_volume_master"] = (
			_loaded_savedata["_setting_volume_master"]
		)
		current_save_data_dictionary["_setting_volume_music"] = (
			_loaded_savedata["_setting_volume_music"]
		)
		current_save_data_dictionary["_setting_volume_sound_effects"] = (
			_loaded_savedata["_setting_volume_sound_effects"]
		)
		pass
	pass
