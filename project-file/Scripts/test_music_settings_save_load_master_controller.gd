extends Node

# After I'm done, I should make a 'documentation' file so that other developers can understand how
# everything works in less time.

@export var _surmenu_path : String = "res://Scenes/prototype_list_select.tscn"
var _cursor_pos : int
var _remembered_buttons_cursor_pos : int
#region Test menu referenced nodes
# Save management is important enough that I want to lower the risk of human error by explicitly
# pointing out what node is responsible for this in-scene.
@export var _saves_manager_node : Node
@export var dummy_control_grabber : Node
#@onready var dummy_control_grabber : Node = get_node(
#	"../Layout/Dummy_Control_Grabber"
#	)
@onready var slider_test_menu_demo_track_volume : Node = get_node(
	"../Layout/VBoxContainer/_volume_slider_master"
	)
@onready var label_test_menu_save : Node = get_node(
	"../Layout/SAVE"
	)
@onready var label_test_menu_load : Node = get_node(
	"../Layout/LOAD"
	)
@onready var label_test_menu_reset_saves : Node = get_node(
	"../Layout/RESET"
	)
@onready var label_test_menu_exit : Node = get_node(
	"../Layout/EXIT"
)
#endregion


func _ready() -> void:
	# If script cannot find savefile manager in-scene, quit. See _demo_save_load_test.gd
	if !is_instance_valid(_saves_manager_node):
		printerr("_demo_save_load_test.gd_ready():
			You're supposed to have a save/load manager in your scene for this script to reference,
			but this reference isn't valid according to Godot.
			
			Make sure you've assigned the saves manager node in-scene via the inspector!
			I don't want this scene to be without a save system, so I'm making this obligatory.
			
			Quitting now.")
		get_tree().quit()
		pass
	
	# Prepare the scene: Choose where cursor starts and decide where this script does UX logic from
	slider_test_menu_demo_track_volume.grab_focus()
	slider_test_menu_demo_track_volume._is_this_node_active = true
	label_test_menu_save.is_hovered = false
	label_test_menu_load.is_hovered = false
	label_test_menu_reset_saves.is_hovered = false
	label_test_menu_exit.is_hovered = false
	_cursor_pos = 0
	_remembered_buttons_cursor_pos = 1
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("up"):
		_navigation_handler("up")
		pass
	if Input.is_action_just_pressed("down"):
		_navigation_handler("down")
		pass
	if Input.is_action_just_pressed("left"):
		_navigation_handler("left")
		pass
	if Input.is_action_just_pressed("right"):
		_navigation_handler("right")
		pass
	if Input.is_action_just_pressed("confirm"):
		_press_the_button_at_current_selection(_cursor_pos)
		pass
	pass

func _navigation_handler(
	_movement_keyword : String
	):
	match _movement_keyword:
		# This script's handling is very explicit.
		# There won't be any guardrails in place for making sure cursor stays in-bounds.
		# 0: Bus slider
		# 1: Save button
		# 2: Load button
		# 3: Reset button
		# 4: Exit button
		"up":
			match _cursor_pos:
				1, 2, 3:
					_cursor_pos = 0
					slider_test_menu_demo_track_volume.grab_focus()
					slider_test_menu_demo_track_volume._is_this_node_active = true
					label_test_menu_save.is_hovered = false
					label_test_menu_load.is_hovered = false
					label_test_menu_reset_saves.is_hovered = false
					#label_test_menu_exit.is_hovered = false
					pass
				4:
					_cursor_pos = 1
					label_test_menu_save.is_hovered = true
					label_test_menu_exit.is_hovered = false
					pass
			pass
		"down":
			match _cursor_pos:
				0:
					_cursor_pos = _remembered_buttons_cursor_pos
					slider_test_menu_demo_track_volume._is_this_node_active = false
					dummy_control_grabber.grab_focus()
					match _cursor_pos:
						1:
							label_test_menu_save.is_hovered = true
							pass
						2:
							label_test_menu_load.is_hovered = true
							pass
						3:
							label_test_menu_reset_saves.is_hovered = true
							pass
					pass
				1, 2, 3:
					dummy_control_grabber.grab_focus()
					_cursor_pos = 4
					label_test_menu_save.is_hovered = false
					label_test_menu_load.is_hovered = false
					label_test_menu_reset_saves.is_hovered = false
					label_test_menu_exit.is_hovered = true
					pass
			pass
		"left":
			match _cursor_pos:
				2:
					_cursor_pos = 1
					label_test_menu_save.is_hovered = true
					label_test_menu_load.is_hovered = false
					label_test_menu_reset_saves.is_hovered = false
					label_test_menu_exit.is_hovered = false
					pass
				3:
					_cursor_pos = 2
					label_test_menu_save.is_hovered = false
					label_test_menu_load.is_hovered = true
					label_test_menu_reset_saves.is_hovered = false
					label_test_menu_exit.is_hovered = false
					pass
				4:
					_cursor_pos = 3
					label_test_menu_save.is_hovered = false
					label_test_menu_load.is_hovered = false
					label_test_menu_reset_saves.is_hovered = true
					label_test_menu_exit.is_hovered = false
					pass
			pass
		"right":
			match _cursor_pos:
				1:
					_cursor_pos = 2
					label_test_menu_save.is_hovered = false
					label_test_menu_load.is_hovered = true
					label_test_menu_reset_saves.is_hovered = false
					label_test_menu_exit.is_hovered = false
					pass
				2:
					_cursor_pos = 3
					label_test_menu_save.is_hovered = false
					label_test_menu_load.is_hovered = false
					label_test_menu_reset_saves.is_hovered = true
					label_test_menu_exit.is_hovered = false
					pass
				3:
					_cursor_pos = 4
					label_test_menu_save.is_hovered = false
					label_test_menu_load.is_hovered = false
					label_test_menu_reset_saves.is_hovered = false
					label_test_menu_exit.is_hovered = true
					pass
			pass
		_:
			printerr("Poorly-handled input!")
			pass
	#print(_cursor_pos)
	pass

func _press_the_button_at_current_selection(_cursor_pos_at_time_of_selection : int):
	match _cursor_pos_at_time_of_selection:
		# If "save" button is pressed...
		1:
			_saves_manager_node._current_save_data_dictionary["_setting_volume_sound_effects"] = (
				slider_test_menu_demo_track_volume.current_value # This gets bus volume, [0.0, 1.0]
			)
			_saves_manager_node._save()
			pass
		# If "Load" button is pressed...
		2:
			_saves_manager_node._load()
			slider_test_menu_demo_track_volume.current_value = (
				_saves_manager_node._current_save_data_dictionary["_setting_volume_sound_effects"]
			)
			pass
		# If "Reset" button is pressed...
		3:
			_saves_manager_node._save_a_default_file()
			_saves_manager_node._load()
			slider_test_menu_demo_track_volume.current_value = (
				_saves_manager_node._current_save_data_dictionary["_setting_volume_sound_effects"]
			)
			pass
		# If "Exit" buttun is pressed...
		4:
			get_tree().change_scene_to_file(_surmenu_path)
			pass
		_:
			pass
	pass
