extends Node
# I'm pretty sure I want this as a node in-scene, not as a Resource.

# It took some studying of documentation, but I think I have a good way of managing saves without
# using ResourceSaver/ResourceLoader. I'm going to use a Dictionary that's stored via file.store_var
# and var _dictionary_name : Variant = file.get_var(), and then verify that the Variant type I've
# just defined is a Dictionary by passing "if (typeof(data) != TYPE_DICTIONARY): printerr("Save
# cannot detect intended dictionary! This should never happen, so I'm treating this as if it were a
# fatal error. Quiting now.") get_tree.quit()

# Seems good enough to me. Let's try it out.

# I was considering making this global, but this likely works better if I load everything needed for
# every scene instead of allowing every scene to have globally-accessible get/set permissions; If
# I do the global idea, then scenes that only need to be active temporarily, like popup menus or
# more generic reusables, could accidentally use save/load functionality when they shouldn't have
# any reason to have this ability on their own.
#
# On that note, I think I'll include public variables that let other scripts from separate contexts,
# like a save station or music slider, set variables from here. I'll need to start noting everything
# that's being used, though. This will likely either be in here or its own legend or README file text.

var _save_filepath : String = "user://_test_savefile.dat"
var _user_wants_to_reset_file : bool = false # Overwrites file with defaults if user wants to reset

#region bridge variables - external scripts should refer to these and not the below Variable dict
var _save_file_version : String = "alpha-2026-12-11" # If save variables need to update, clear data 
# (This needs to be changed with a better system at some point if this project becomes bigger)
@export var _savedata_audio_bus_master : float # See whatever I named music slider script(s) as.
@export var _savedata_audio_bus_music : float # See _savedata_audio_bus_master
@export var _savedata_audio_bus_sound_effects : float # See _savedata_audio_bus_master
#endregion

#region save file management - don't reference these dictionaries from outside this script!
## NOTE:
#    These are the defaults for what's currently expected for this project.
#  If there's already a valid save file, this Dictionary will be overwritten.
#  This needs to be set of type Variant to work with this save/load method; In practice this should
#  functionally and exclusively be used as a Dictionary.
## NOTE:
#      From GDScript documentation:
#    Variant get(key: Variant, default: Variant = null) const
#        This will always call whatever is in the second argument regardless of if first arg exists.
#    dict.get("key", expensive_function())
#        This gets a key, and then lets me use a (likely) returnable function if key doesn't exist.
#    dict.get("key") if dict.has("key") else expensive_function()
var _current_save_data_dictionary : Variant = {
	"_save_file_version" : _save_file_version,
	"_setting_volume_master" : _savedata_audio_bus_master,
	"_setting_volume_music" : _savedata_audio_bus_music,
	"_setting_volume_sound_effects" : _savedata_audio_bus_sound_effects
}
var _default_save_data_dictionary : Variant = {
	"_save_file_version" : _save_file_version,
	"_setting_volume_master"        : 0.8, # Scales range [0.0, 1.0]
	"_setting_volume_music"         : 0.8, # Scales range [0.0, 1.0]
	"_setting_volume_sound_effects" : 0.8, # Scales range [0.0, 1.0]
}
#endregion

func _ready() -> void:
	if _user_wants_to_reset_file:
		# Overwrite the file with defaults; This shouldn't affect 'saved game' files. I think.
		_save_a_default_file()
		pass
	# I should probably compare against the file's variable for this after calling a load funcion.
	elif (_save_file_version != "alpha-2026-12-11"):
		# Overwrite the file with defaults. I should make a better system if this project gets big.
		pass
	else:
		# Load file normally. If file isn't at path, create it and do first time initialization
		##NOTE: AI overview advises using ResourceLoader.exists("path") to account for resource
		# remapping. I'll need to study this in order to understand what that means.
		if FileAccess.file_exists(_save_filepath):
			_load()
		else:
			_save_a_default_file()
			pass
		pass
	pass

# Save default data; Called if the game doesn't detect a save file.
func _save_a_default_file():
	var _default_savedata : Variant = _default_save_data_dictionary
	var _working_file := FileAccess.open(_save_filepath, FileAccess.WRITE)
	# If file failed to write or read, inform user and quit.
	if !_working_file:
		printerr("_demo_save_load_test.gd: _save_a_default_file()
		Couldn't open the newly-created save file! It probably either failed
		to write (save), oc faired to read (load).")
		# I'm not entirely sure why, but get_tree.quit() isn't working.
		pass
	# Stores Variant dictionary
	_working_file.store_var(_default_savedata)
	# I don't remember the specifics, but it's apparently important to 'close stream' before leaving
	_working_file.close()
	pass

# Save currently held data.
func _save() -> void:
	var _unsaved_data : Variant = _current_save_data_dictionary
	var _working_file := FileAccess.open(_save_filepath, FileAccess.WRITE)
	if !_working_file:
		printerr("_demo_save_load_test.gd: _save_a_default_file()
		Couldn't open the newly-created save file! It probably either failed
		to write (save), oc faired to read (load).
		
		Quitting now.")
		get_tree().quit()
		pass
	#_working_file.store_string(JSON.stringify(data, "\t"))
	_working_file.store_var(_unsaved_data)
	_working_file.close()
	pass

# Change currently held data to reflect what's in the save file. Save file should exist by now.
func _load() -> void:
	if FileAccess.file_exists(_save_filepath):
		# Get the text from the file
		var _working_file := FileAccess.open(_save_filepath, FileAccess.READ)
		#var _extracted_text := _working_file.get_as_text()
		var _loaded_savedata : Variant = _working_file.get_var()
		_working_file.close()
		
		#printerr("Extracted data: ", _loaded_savedata) # This confirms that I'm on the right track
		if typeof(_loaded_savedata) != TYPE_DICTIONARY:
			printerr("_demu_save_load_test.gd_load():
			Save file isn't storing a dictionary! I refuse to do data sanitization.
			
			Quiting now.")
			get_tree().quit() # This didn't work before in this file because this extended Resource
			pass
		
		# This is where you should start setting data. I can probably iterate over this dictionary.
		# The only flaw I see with this method is that I cannot save a single value at a time; I'm
		# forced to save everything in the game at once per save file generated. If I want something
		# more advanced, like having a save/load function that only targets music volume and a
		# save/load function that only targets what levels are available, then I'll need to rework
		# resources and paths with that in mind. I also need to study how resource remapping works,
		# and if I'd prefer to store saves in the user's relevant 'user' directory compared to
		# the game's current directory. (Do I want saves to be deleted with the game or do I want
		# savedate files to be stored in a semi-permanent space? Decisions, decisions.)
		_current_save_data_dictionary["_save_file_version"] = (
			_loaded_savedata["_save_file_version"]
		)
		_current_save_data_dictionary["_setting_volume_master"] = (
			_loaded_savedata["_setting_volume_master"]
		)
		_current_save_data_dictionary["_setting_volume_music"] = (
			_loaded_savedata["_setting_volume_music"]
		)
		_current_save_data_dictionary["_setting_volume_sound_effects"] = (
			_loaded_savedata["_setting_volume_sound_effects"]
		)
		# I'll need to make some sort of event listener that triggers after _load is called.
		pass
	pass
