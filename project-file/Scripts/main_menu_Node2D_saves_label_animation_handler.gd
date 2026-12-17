extends Node2D
## NOTE: This script is responsible for managing the Node2D 'labels' that are in the main menu
##   layout/system design; It's being used in the saves select menu to animate the Node2D's
##   easing (position), and to animate the Node2D's bounce effect (position). 
##   
##   It's being applied to the bigger labels that read "File 1", "File 2", etc.
##
## NOTE: RELEVANT EQUATIONS FOR THIS SCRIPT'S ANIMATIONS:
##   Ease animation:
##   - _position_ease_two_frame_difference += ( (desired - 2_fr_diff) * (ease ** exp) )
##   
##   Bounce animation:
##   - _bounce_position_offset = _starting_bounce_velocity * _bounce_direction * _bounce_decay
##   - (
##       Every time positional ease is "Grounded", _bounce_decay is subtracted from.
##       When _bounce_decay is 0.0, animation stops playing.
##     )

@export var _flag_developer_printing : bool = false

#region - Positional easing animation variables
## Target ease setting that may be used outside of this script to tweak something small as needed.
@export var _position_ease_amount : float = 0.35
## Target ease setting that may be used outside of this script to tweak something small as needed.
@export var _position_ease_exponent : float = 1.25
## Used to start/stop animation work from being done in the background to save resources.
## _position_ease_two_frame_difference sets 0 whenever this is about to set false.
var _is_animating_position : bool = false
## The objective offset ultimately used to inform _position_ease_two_frame_difference how to set.
var _navigation_position_offset : Vector2 = Vector2(0.0, 0.0)
## Used to inform _navigation_position_offset of what position to ease the target label texture to.
var _originally_desired_position_offset : Vector2 = Vector2(0.0, 0.0)#:
#	set(setter_value):
#		_desired_position_offset = setter_value
#		_originally_desired_position_offset = setter_value
#		pass
## WARNING: This apparently isn't being used anywhere anymore.
##   I'm surprised it took this long to find a serious mistake while cleaning these scripts.
#var _desired_position_offset : Vector2 = Vector2(0.0, 0.0)
## Used with below var to update _position_ease_two_frame_difference.
var _position_ease_total_this_frame : Vector2 = Vector2(0.0, 0.0)
## Used with above var to update _position_ease_two_frame_difference.
var _position_ease_total_previous_frame : Vector2 = Vector2(0.0, 0.0)
## Gets difference between two frames to tell label how much to move posiition every frame.
var _position_ease_two_frame_difference : Vector2 = Vector2(0.0, 0.0)
#endregion

#region - Bounce animation variables
## Used to start/stop animation work from being done in the background to save resources.
var _is_animating_bounce_velocity : bool = false
## Used as the main component in bounce animation; Resets every bounce according to below vars.
var _current_bounce_velocity : float = 0.0
## Used to initialize bounce animation, sets to _current_bounce_velocity when "grounded".
var _starting_bounce_velocity : float = 0.0
## Used to initialize bounce animation, sets to _current_boun[...] at weaker amounts when "grounded"
var _bounce_decay : float = 1.0:
	set (value): #BUG: Godot doesn't let me inline this, I may as well cancel this entire project.
		# I don't want this value to fall below 0; Positional animation would run out of bounds.
		_bounce_decay = clampf(value, 0.0, INF)
		pass
## Used to initialize bounce animation, sets to _current_bounce_velocity when "grounded".
var _bounce_direction : float = 1.0
## Updated with small every frame in order to figure out how much to affect position.
## BUG: There's a bug where position doesn't reset properly, and I had to bruteforce a float value
##   during testing to approximate the position being reset instead. This is probably because I
##   forgot to multiply by the _delta value in _process. I'll need to check if other scripts have
##   this mistake or not.
var _bounce_position_offset : float = 0.0
## Used to understand when to repeat a bounce, which leads to _bounce_decay ending bounce animation.
var _net_bounce_difference : float = 0.0 #BUG: This should offset to 0 when done. Search below:"BUG"

## WARNING: Below three variables seem to be unused; Script works, they'll likely be deleted later.
@warning_ignore("unused_private_class_variable")
var _bounce_animation_total_this_frame : float = 0.0
@warning_ignore("unused_private_class_variable")
var _bounce_animation_total_previous_frame : float = 0.0
@warning_ignore("unused_private_class_variable")
var _bounce_animation_two_frame_difference : float = 0.0
#endregion





## Called every frame. '_delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Updates position easing animation.
	if _is_animating_position: # Sets true when _update_position_info() is used by controller script
		_handle_labels_position_easing()
	# Updates bounce easing animation.
	if _is_animating_bounce_velocity: # Sets true when _start_bounce_animation() is used by master.
		_handle_bounce_animation()
	#NOTE: This math relies on frame-by-frame changes over time instead of having all changes poured
	#   into a single variable. Works fine!
	position += ( # All of these variables are agnostic of everything outside of their own scopes.
			_position_ease_two_frame_difference # Animates overall position
			+ Vector2(0.0, _bounce_position_offset) # Animates bounce-specific position
			)
	# End of _process().
	pass


## Animates Node2D moving in any direction; Currently only used to ease everything left/right.
func _handle_labels_position_easing() -> void:
	# NOTE: Easing equation: pos = pos + ( (desired-pos) * (ease**exp) )
	
	# Used to compare difference in position over time; Sets '_position_ease_two_frame_difference'
	_position_ease_total_previous_frame = (
		_navigation_position_offset
	)
	# Tracks overall position easing, in order to identify where to ease to and when to stop easing.
	_navigation_position_offset = (
			_navigation_position_offset
			+ (
				(_originally_desired_position_offset - _navigation_position_offset)
				* (_position_ease_amount ** _position_ease_exponent)
				)
			)
	# Used to cumpare difference in position over time; Sets '_position_ease_two_frame_difference'
	_position_ease_total_this_frame = (
		_navigation_position_offset
	)
	# Sets 'position' value for the Node2D.
	_position_ease_two_frame_difference = (
		_position_ease_total_this_frame - _position_ease_total_previous_frame
		)
	
	# Stops animating position when Node2D is near final position.
	if _navigation_position_offset.distance_to(_originally_desired_position_offset) < 0.01:
		# Node2D will continue moving by this amount if this isn't reset.
		_position_ease_two_frame_difference = Vector2(0.0, 0.0)
		_is_animating_position = false
		if _flag_developer_printing:
			print("No longer animating position ease!")
	# End of _handle_labels_position_easing().
	pass


## Animates bouncing Node2D either up or down. I think I can find a way to do this horizontally, too.
func _handle_bounce_animation() -> void:
	# Sets 'position' value.
	_bounce_position_offset = (_current_bounce_velocity * _bounce_direction * _bounce_decay)
	# Used to figure out if bounce needs to repeat; Repeats will lower _bounce_decay.
	_net_bounce_difference += _bounce_position_offset
	# Applies simulated gravity for bounce effect. Sets _bounce_position_offset.
	_current_bounce_velocity -= 1.5

	# If _bounce_direction is pointed upwards...
	if _bounce_direction < 0:
		# ... and _net_bounce_difference says simulated bounce position is near zero...
		if _net_bounce_difference >= -0.1:
			# ... reset bounce animation and set a weaker bounce effect until _bounce_decay is 0.0
			_current_bounce_velocity = (
				_starting_bounce_velocity * _bounce_direction * _bounce_decay
				)
			_bounce_decay -= 0.3
			pass
		pass
	# If _bounce_direction is pointed downwards...
	elif _bounce_direction > 0:
		# ... and _net_bounce_difference says simulated bounce position is near zero...
		if _net_bounce_difference <= 0.1:
			# ... reset bounce animation and set a weaker bounce effect until _bounce_decay is 0.0
			_current_bounce_velocity = (
				_starting_bounce_velocity * _bounce_direction * _bounce_decay
				)
			_bounce_decay -= 0.3
			pass
		pass
	# If _bounce_direction is somehow neither of these things, print an error to console.
	else:
		printerr("[node-menu-mock-1-save-select-menu-label-animator.gd]_handle_bounce_animation():
			The float _bounce_direction is somehow equal to 0. This shouldn't be possible.")
		pass
	
	# End the animation if _bounce_decay is at zero
	if _bounce_decay == 0.0:
		# Figure out what was supposed to be the offset for 'position' in order to fix animation bug
		if _flag_developer_printing:
			print("No longer animating bounce!")
		# BUG: Bruteforced float.
		# This is a very poor-quality solution to making sure Node2D isn't weirdly offset, but it
		#   at least works on my computer without any issues.
		#   ... I realize that's a line that a lot of programmers are probably going to roll their
		#   eyes at, but it's true. The problem here is that the savefile label'sb ounce animation
		#   will leave an undesired positional offset when it's done animating, meaning this can go
		#   offscreen if this animation is triggered enough times. I'm moving on, but I'll tag this
		#   as a bug to evenutually come back to using Linux's grep command before leaving.
		position -= Vector2(0.0, -2.875)
		# Stops modifying 'position' value. Node2D will go off-screen if this isn't set to zero.
		_bounce_position_offset = 0.0
		# Stops running this function, of which is responsible for modifying 'position' value.
		_is_animating_bounce_velocity = false
		pass
	# End of _handle_bounce_animation().
	pass


## Will I aptly rename this to "_start_position_ease_animation()"? No! I'm not backtracking for this
func _update_position_info( # -> void:
	_position_to_be_set : Vector2,
	_snap_to_this_position_immediately : bool = false
	) -> void:
	# Tells this script to start using the easing function
	_is_animating_position = true
	_position_ease_total_this_frame = Vector2(0.0, 0.0)
	_position_ease_total_previous_frame = Vector2(0.0, 0.0)
	
	# If this script isn't told to snap to this position, start running easing function.
	if !_snap_to_this_position_immediately:
		_originally_desired_position_offset = _position_to_be_set
		pass
	else:
		position = _position_to_be_set
		pass
	# End of _update_position_info().
	pass


## Only works in y axis. In Godot, Y+ is down.
## NOTE: Equation: 'Animation Frames' = starting_set_force * direction * decay_multiplier
func _start_bounce_animation(_bounce_force : float, _set_bounce_direction : String = "Down"):
	# WARNING: I only want this to start if script isn't already animating; It'll break otherwise.
	if !_is_animating_bounce_velocity:
		# Resets relevant tracking variables that manage what position to set frame-by-frame.
		_is_animating_bounce_velocity = true
		_net_bounce_difference = 0.0 # This is used to adjust final position when animation is done.
		_bounce_decay = 1.0 # Anim repeats when position near 0; Multipl. by this to reduce + stop.
		# WARNING: These are likely obsolete variables.
		# Following three vars are used to figure out how much to adjust final position by when done
#		_bounce_animation_total_this_frame = 0.0
#		_bounce_animation_total_previous_frame = 0.0
#		_bounce_animation_two_frame_difference = 0.0
		
		# Set _bounce_direction. See documenting comment at the start of this function.
		match _set_bounce_direction:
			"Up":
				_bounce_direction = -1.0
			"Down":
				_bounce_direction = 1.0
			_:
				printerr("[node-menu-mock-1-save-select-menu-label-animator.gd]
				_start_bounce_animation():
					You need to set a valid bounce direction in-script! Defaulting to 'Down'.")
				_bounce_direction = 1.0 # Y+ points downwards in this context.
			pass
		# Referenced when anymation has to repeat after "landing". Multiplied with _decay and _dir
		_starting_bounce_velocity = _bounce_force
		# This is the effective start of the bouncing animation; See _handle_bounce_animation().
		_current_bounce_velocity = (_starting_bounce_velocity * _bounce_direction * _bounce_decay)
	# If this Node2D is already handling a bounce animation, don't attempt to reset it.
	else:
		print("[node-menu-mock-1-save-select-menu-label-animator.gd]_start_bounce_animation():
			The script that's attached to the Node2D with textures in it was told to start its
			bounce animation, but it's being ignored because it thinks it's already being run.
			Animation shouldn't be longer than a few seconds.
			
			Animation will not play as a result.")
	# End of _start_bounce_animation().
	pass
