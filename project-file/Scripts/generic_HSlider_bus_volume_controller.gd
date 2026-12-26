extends HSlider
# This script is kind of hard to read.
# NOTE: I don't feel like having an external script manage calling saves, so I'll just call
# save_savedata() whenever the slider is used. This script assumes that another script has called
# a relevant save function.

@export var _save_manager : Node # I'm going to start assigning paths in-editor from now on.
@export var _target_bus_name : String
@export var _save_dictionary_key : String # = "_setting_volume_master"
var _target_bus_index
@export var _step_amount : float = 0.05
var current_value : float:
	set(setter_value):
		current_value = clampf(setter_value, 0.0, 1.0)
		value = current_value
		pass
var _wait_time_before_repeating_input : float = 0.15
var _repeating_input_interval : float = 0.075
var _is_user_currently_holding_left : bool = false
var _is_user_currently_holding_right : bool = false
var _how_long_has_user_held_down_left_or_right : float = 0.0
var _repeating_input_interval_timer : float = 0.0
var _is_this_node_active : bool = false # This sets by whatever controller/manager script is active





func _ready() -> void:
	_target_bus_index = AudioServer.get_bus_index(_target_bus_name)
	value_changed.connect(_on_value_changed)
	value = db_to_linear(AudioServer.get_bus_volume_db(_target_bus_index))
	current_value = value # This has a setter function built-in. I'll keep this here until cleanup.
	# I'm assuming load has already been called as the scene is loaded in.
	# WARNING: Make sure that Localscope_Savadata_Manager is above any script that can call 
	# load_savedata() in the scene tree. Like this one.
	# NOTE: I took a detour to work on my neocities; I don't quite remember if I set a range for
	# this value. Assuming it's supposed to be [0.0, 1.0]
	current_value = _save_manager.current_save_data_dictionary[_save_dictionary_key]
	pass


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("left") && _is_this_node_active:
		_is_user_currently_holding_left = true
		current_value -= abs(_step_amount)
	if Input.is_action_pressed("left") && _is_this_node_active:
		if _is_user_currently_holding_left && !_is_user_currently_holding_right:
			if _how_long_has_user_held_down_left_or_right > _wait_time_before_repeating_input:
				_repeating_input_interval_timer += _delta
				if _repeating_input_interval_timer > _repeating_input_interval:
					_repeating_input_interval_timer -= _repeating_input_interval
					current_value -= abs(_step_amount)
			else:
				_how_long_has_user_held_down_left_or_right += _delta
	if Input.is_action_just_released("left"):
		_is_user_currently_holding_left = false
		_how_long_has_user_held_down_left_or_right = 0.0
		_save_manager.current_save_data_dictionary[_save_dictionary_key] = current_value
		_save_manager.save_savedata()
	if Input.is_action_just_pressed("right") && _is_this_node_active:
		_is_user_currently_holding_right = true
		current_value += abs(_step_amount)
	if Input.is_action_pressed("right") && _is_this_node_active:
		if _is_user_currently_holding_right && !_is_user_currently_holding_left:
			if _how_long_has_user_held_down_left_or_right > _wait_time_before_repeating_input:
				_repeating_input_interval_timer += _delta
				if _repeating_input_interval_timer > _repeating_input_interval:
					_repeating_input_interval_timer -= _repeating_input_interval
					current_value += abs(_step_amount)
			else:
				_how_long_has_user_held_down_left_or_right += _delta
	if Input.is_action_just_released("right"):
		_is_user_currently_holding_right = false
		_how_long_has_user_held_down_left_or_right = 0.0
		print(_save_manager.current_save_data_dictionary[_save_dictionary_key])
		_save_manager.current_save_data_dictionary[_save_dictionary_key] = current_value
		_save_manager.save_savedata()
	pass


func _on_value_changed(_input_index : float) -> void:
	AudioServer.set_bus_volume_db(
		_target_bus_index,
		linear_to_db(_input_index)
	)
	pass
