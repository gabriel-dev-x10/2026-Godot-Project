extends Node2D

## This is the first scene Godot will load into. Set scene in here. Used for GitHub sightreadability

# Maybe I should start putting changelog stuff in here from now on. I should figure out a decent 
# styling for these.

@export var _target_scene : String = (
	"res://Scenes/_demo_level_select.tscn"
)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	get_tree().change_scene_to_file(_target_scene)
	pass
