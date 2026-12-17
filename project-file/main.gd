extends Node2D
## This is the first scene Godot will load into. Set scene in here.
## I did this for better GitHub sightreadability; I'm sure there are people who
## aren't familiar with how Godot works. If that's you, make sure to check in
## with the scenetrees in the res:// ("project-file") directory; This script is
## in the only node that main.tscn has, named Node2D. All scripts in scenetrees
## are loaded and executed automatically.

## NOTE:
##   - For anyone viewing this in-editor: I like to type code up to the style
##       guide's limit advisory (where the 2nd white line is), at 100
##       characters! Use the bottom-right 100% GUI element, or use Ctrl+<+/->;
##       Ctrl+<scroll wheel to zoom in and out until you can see the 2nd bar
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


# Maybe I should start putting changelog stuff in here from now on. I should figure out a decent
# styling for these.

## CHANGELOG:
##   1) The main menu prototype is finally completed! I'll just need to connect more functionality
##      in order to have this go anywhere, but I don't think I'll have anything else planned besides
##      *maybe* redoing how how I structure which screen shows first while I get ready to make a
##      character controller after I get some extra personal cleanup and maintenance done on my end,
##      like formalizing the notes I've taken since I've started this project into my offline
##      Obsidian vault that's on my end, and adding a bunch of smaller touchups to my portfolio
##      page.
##   
##      Happy gaming!
##
##   2) I've cleaned up all code to better fit Godot's recommended style guide at the following link
##         https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide
##      There should now be less dumb comments like that TF2 joke I made during debugging that said
##      'remember son, dying is gay' that slipped my mind to remove before pushing to GitHub.
##
##        Now, I seriously doubt that I even need to clarify this for the average person, but just
##      in case, I'll cover my bases now for this commit: Racism, sexism (misogyny, misandry),
##      homophobia, transphobia, xenophobia and so forth, in general terms, are morally
##      unacceptable, because it's not OK to assign harsh judgement against other people based on
##      superficial and immutable traits that don't ultimately matter for how people should evaluate
##      the worth of another human being. If you think otherwise with regards to myself for any 
##      reason whatsoever, please assume I'm gay and move on with your life. I'm here to have fun
##      while programming, and will obviously show more restraint in professional/formal contexts.
##      The purpose of this repository is to add credibility to my track record and to show that I
##      know what I'm doing. That benig said, it's actually really nice to see the noticeable growth
##      in skill over the last few months despite how busy I'm used to being.
##
##   3)
##     I renamed a bunch of scripts in this projectfile's (res://) scope to better fit Godot's style
##     guide recommendations, and to be very obvious where scripts are supposed to be used, and what
##     their use cases are, with the added effect of being able to read these names faster when
##     using a linux command like "ls -la "*main_menu*", for example. Say goodbye to the scripts
##     having prepended underscores everywhere!

##NOTE: A list of stuff for me to study:
##   - Using ResourceLoader.exists("path") to account for resource remapping. I've already made up
##       my mind on how to handle saving, but it couldn't hurt to understand what's going on there.
##   - How Godot resolutions work with the in-scene camera. I seem to be able to resize the runtime
##       window and have the camera proportions go outside of the rectangular shape that I was
##       expecting.

## The first scene that we're going to.
@export var _target_scene : String = (
	"res://Scenes/prototype_list_select.tscn"
)





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. '_delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	get_tree().change_scene_to_file(_target_scene)
	pass
