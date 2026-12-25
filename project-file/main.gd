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
##       Fixed main_menu_master_controller.gd attempting to move back to the older list select
##       scene, which coincidentally works because it chose to appear in my project file just
##       before I pushed to GitHub. I'll clean the other files again later, they're dependencies.
##
##       On that note, I think I'll start exporting node references so that Godot remaps name
##       changes and scene changes without requiring manual tweaking every time I change something.
##
##   2)
##       Disabled audio sliders functionality in the options menu of main_menu.tscn until I'm ready
##       to work on them properly. They're too annoying to leave active.
##
##   3)
##       I tested the new changes on a friend's device by showing them how to use git, and in doing 
##       so, I've somehow:
##        - Crashed the game upon entering the main menu scene, I'm guessing due to the saves
##          manager not knowing how to handle making a new save file for the first time, somehow
##          leading to main_menu_master_controller.gd thinking that none of the nodepath references
##          were valid.
##        - Created duplicate, old scene files in the "Scenes" directory before pushing to GitHub
##        - Created duplicate shader scripts in the "Scenes" directory before pushing to GitHub
##        - Created duplicate GDS scripts in the "Scenes" directory before pushing to GitHub
##        - Left in a serious bug with the music slider in "main_menu.tscn" that resulted in the
##          end-user being able to change the audio volume despite (I'd assume) not having Godot's
##          UI focus system active. I'll have to go back and verify this.
##        - Noted _list_selection.tscn, _demo_level_select.tjcn, and _prototype_list_select.tscn 
##          being present in the project file's filesystem, which all seem to be different 
##          variations of the same scene that are, respectively, all effectively undocumented 
##          snapshots of the same scene throughout different points of this project developed since
##          August 2026 to December 2026, in chronological order. How did this happen, you may ask?
##          I honestly couldn't tell you. Maybe git wanted to keep "deleted" files inside the main
##          branch that were removed while I was working on newstate, which stayed on the GitHub
##          branches without me noticing until I cleaned up?
##   
##       How is most of this even possible? Did I roll a natural 1 while attempting to push to
##       GitHub or something?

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
