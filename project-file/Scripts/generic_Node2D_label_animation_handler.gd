extends Node2D

@warning_ignore("unused_private_class_variable")
@export var _flag_developer_printing : bool = false
var _label_position_animation_ease_amt : float = 0.525
var _label_position_animation_ease_exp : float = 2.5
# There should ideally only be two child labels: The one behind and the one in front. Counts from 0.
@export var _label_child_image_to_be_animated : int = 1
@export var _original_position : Vector2 # Remembers where the black label started from for resets.
# This "@export" is just a lazy way to draw any reviewer's eyes to it until I'm ready to clean up.
@export var _animation_offset_target : Vector2 = Vector2(0.0, -10.0)
var _is_currently_animating_button_black_image_with_text_on_it : bool = false
var _desired_image_offset : Vector2
var is_hovered : bool = false:
	set(required_Godot_variable):
		_is_currently_animating_button_black_image_with_text_on_it = true
		match required_Godot_variable:
			true:
				_desired_image_offset = _animation_offset_target
				pass
			false:
				_desired_image_offset = Vector2(0.0, 0.0)
				pass
		pass





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_original_position = get_child(_label_child_image_to_be_animated).position
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_handle_visual_for_label_button_easing(delta)
	#if _flag_developer_printing: print("Current position: ", get_child(_label_child_image_to_be_animated).position)
	#if _flag_developer_printing: print("Is currently animating: ",_is_currently_animating_button_black_image_with_text_on_it)
	#if _flag_developer_printing: print("Target position: ", _original_position + _animation_offset_target)
	# Test that this selects properly; Delete when ready.
	#get_child(_label_child_image_to_be_animated).visible = false
	pass

func _handle_visual_for_label_button_easing(_delta : float) -> void:
	if _is_currently_animating_button_black_image_with_text_on_it:
		# Uses an easing function to animate label position: pos=pos+((desired-pos)*(ease**exp))
		get_child(_label_child_image_to_be_animated).position = (
			get_child(_label_child_image_to_be_animated).position
			+ (
				(
					(_original_position + _desired_image_offset)
					- get_child(_label_child_image_to_be_animated).position
				) * (_label_position_animation_ease_amt ** _label_position_animation_ease_exp)
			)
		)
		if (
				get_child(_label_child_image_to_be_animated).position.distance_to(
					_original_position + _desired_image_offset
				)
			) < 0.01:
			get_child(_label_child_image_to_be_animated).position = (
				_original_position + _desired_image_offset
			)
			_is_currently_animating_button_black_image_with_text_on_it = false
			pass
		pass
	pass

#func read_test():
#	print("test")
