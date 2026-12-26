extends Node2D
## This is the first scene Godot will load into. Set scene in here.
## I did this for better GitHub sightreadability; I'm sure there are people who
## aren't familiar with how Godot works. If that's you, make sure to check in
## with the scenetrees in the res:// ("project-file") directory; This script is
## in the only node that main.tscn has, named Node2D. All scripts in scenetrees
## are loaded and executed automatically.

## ----------------------------------------------------------------------------
##
##              PRESS F5 TO RUN THIS PROJECT IN A NEW WINDOW!
##              F8 TO QUIT, ENTER TO SELECT, SHIFT TO CANCEL.
##
## ----------------------------------------------------------------------------

## NOTE:
##   - For anyone viewing this in-editor: I like to type code up to the style
##       guide's limit advisory (where the 2nd white line is), at 100
##       characters! Use the bottom-right 100% GUI element, or use Ctrl+<+/->/
##       Ctrl+<scroll wheel> to zoom in and out until you can see the 2nd bar
##       included near the very rightside of your window! To show more
##       on-screen, either click the little 'fullscreen' icon at the top-right
##       of this window, or use Ctrl+Shift+F11 to enter/exit focused mode.
##     
##       I'll be using the full 100 characters for the rest of this file!
##     
##   - For my input map, I'm using physical keys (key positions on keyboard), 
##       not Unicode keys (the typed character when a key is pressed). Anyone
##       using custom keyboard layouts should be in the clear for this project,
##       but I'll still likely be using QWERTY layouts as reference when
##       you're in a tutorial or the like.


## CHANGELOG:
##   1)
##        Made a new sound effect for navigating the main menu, and added it to the level select
##        prototype from around the start of this project.
##
##   2)
##        Fixed the main menu design's options menu with regards to:
##          - Visuals - HSliders are correct size, and I've fixed a bug from incorrectly setting
##            cursor position.
##          - UX - Moving sliders updates relevant savedata, to be reused when entering the scene.
##          - UX - Pressing option's "Reset" button works, and shows changes immediately.
##        Also tweaked volumes a little bit to sound more consistent (Not tested with headphones)
##
##   3)
##        Changed even more file's names as a part of general cleanup, and fixed what I'm pretty
##        sure were git management mistakes since I'm still learning basic use.
##       
##        On the bright side, I'm now experienced enough to know I have bad notes on basic git use.
##        I'll get to improving that soon.

##NOTE: A list of stuff for me to study:
##   - Using ResourceLoader.exists("path") to account for resource remapping. I've already made up
##       my mind on how to handle saving, but it couldn't hurt to understand what's going on there.
##   - How Godot resolutions work with the in-scene camera. I seem to be able to resize the runtime
##       window and have the camera proportions go outside of the rectangular shape that I was
##       expecting.
##   - How git works beyond an overview explanation. Deleting files don't work as expected.
##     (See main.gd changelog, 2026-12-18)





## The first scene that we're going to.
@export var _target_scene : String = (
	"res://Scenes/prototype_list_select.tscn"
)
# Called every frame. '_delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	get_tree().change_scene_to_file(_target_scene)
	pass
