extends Node
## WARNING:
##   This script is going to be deleted after I push to GitHub.

# NOTE: This script is only supposed to be used in _demo_save_load_test.tcsn;
# This script is me figuring out how to have this project remember changes made
# to "mock menu 1"'s options menu (for music/sound effects only). This could
# actually lead to a proper save system being put in place, but I need to know
# what this would look like before continuing.

#region tutoral following
@onready var _save_filepath = "user://test.tres" # Tutorial says to respect 
# .tres extension because this is a resource. Tutorial name is player_data.tres

# In tutorial: @onready var downer : CharacterBody2D = $Downer
# In tutorial: Character2D script "downer.gd": @export var player_data :
# PlayerData
# @onready var playerData = downer.player_data
# This feels like I'm working with JavaScript cookies again...
#endregion

#region player_data.gd contents
#extends resource
#class_name PlayerData
@export var playerName : String
@export var health : int
@export var inventory : Array[String]
#endregion

@onready var _label : RichTextLabel = get_node("../Layout/Test_Label")

func _ready() -> void:
	_label.text = "test"
	pass

# I saw a tutorial going over "FileAccess.file_exists()" and 
# "FileAccess.open()", but these feel too awkward to use. I'm going to explore
# options.

# This newer method more explicitly leaves serious vulnerabilities in terms of security;
# This will load ANYTHING from filepath, which can include harmful code that would be run when
# the load function is called.

# Alright, I'm backing out of using ResourceSaver/ResourceLoader. I like this method, but it's best
# that I just use a method that's actually secure (even if this is only a problem if someone shares
# or trades save files external to this game, opening an attack vector for harmful code isn't smart)

# I have to stop my work session now, but if I want to continue, there should be a fix following
# these links:
#         https://youtu.be/sbOIv4UiuTM
#         https://www.youtube.com/watch?v=lXO5Jt957BA

func _demo_save_function() -> void:
#	ResourceSaver.save(playerData, _save_filepath)
	pass

func _demo_load_function() -> void:
#	if ResourceLoader.exists(_save_filepath):
		# Note from tutorial: arg 3 defaults ResourceLoader.CACHE_MODE_REUSE, which tries to pull
		# from the same file that was saved before, from cache. I don't want that in this case,
		# because newer saves will be ignored in favour of the firstmost remembered save file.
		# Note from me: I think it's actually ResourceLoader.CacheMode = 1 instead of above note.
#		playerData = ResourceLoader.load(_save_filepath, "", 0)
		# You can update stuff on-screen with another function in here
#	else:
#		return
	pass
