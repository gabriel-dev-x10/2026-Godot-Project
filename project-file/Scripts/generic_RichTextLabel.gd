extends RichTextLabel

# I wanted a RichTextLabel that looked like what I had made for the level select stuff, but I
# didn't want to make the BBCode in an HTML format (color.r,.g,.b are scaled 0.0 to 1.0, NOT 0-255 
# or 00-FF/base-16). And thus, the generic use-case RichTextLabel was born.

## --- DEBUGGING FLAGS ---
# Flags to toggle to make debugging easier.
@warning_ignore("unused_private_class_variable")
@export var _flag_developer_printing : bool = false
# --- END OF DEBUGGING STUFF ---

## --- COLOR STUFF ---
@export var _set_color_to_outline : bool = false

@export var _current_color : Color = Color(
	255.0/255.0, # current_color.r, NOT ~.x
	255.0/255.0, # current_color.g, NOT ~.y
	255.0/255.0, # current_color.b, NOT ~.z
	255.0/255.0  # current_color.a (alpha)
)

@export var _outline_color : Color = Color(
	003.0/255.0,
	005.0/255.0,
	017.0/255.0,
	255.0/255.0
)
# --- END OF COLOR STUFF ---

## --- BBCODE STUFF ---
@export var _bbcode_outline_size : float = 15.0
@export var _bbcode_shake_rate : float = 1.0
@export var _bbcode_shake_level : float = 9.0
@export var _bbcode_shake_connected : int = 0 # Boolean. 1 = All chars move in sync, 0 = Non-uniform
@export var _bbcode_tornado_radius : float = 0.
@export var _bbcode_tornado_frequency : float = 2.0
@export var _bbcode_tornado_connected : int = 0 # Boolean. 1 = All chars move in sync, 0 = Non-uniform
# --- END OF BBCODE STUFF ---

## --- OTHER ---
@export var _label_theme : Theme
var _label_font_size : float = 5699.0 # This setting doesn't work. You'll need to set in inspector.
# --- END OF OTHER STUFF ---

## --- POSITION EASING STUFF ---
@export var _should_ease_into_position : bool = false
@export var _desired_position : Vector2 = Vector2(
	0.0,
	0.0
)
@export var _position_ease_amount : float = 0.25
@export var _position_ease_exponent : float = 2.5
@export var _should_set_starting_position : bool = false
@export var _starting_position_to_set : Vector2 = Vector2(
	0.0,
	0.0
)
# --- END OF POSITION EASING STUFF ---





## --- MAIN CODE ---

func _ready() -> void:
	
	if _should_set_starting_position:
		position = _starting_position_to_set
	
	
	# Handle BBCode stuff
	fit_content = true
	clip_contents = false
	autowrap_mode = TextServer.AUTOWRAP_OFF
	theme = _label_theme
	set("default_font_size", _label_font_size)
	
	bbcode_enabled = true
	
	# Prepares formatted text
	var _func_label_original_text = text
	var _func_label_preparation_text = (
		"[outline_size=%s]" + # '%s" now has a unique color in scripts? Nice.
		"[outline_color=%s]" +
		"[tornado radius=%s freq=%s connected=%s]" +
		"[shake rate=%s level=%s connected=%s]" +
		"%s" +
		"[/shake][/tornado][/outline_color][/outline_size]"
	)
	var _func_label_bbcode_friendly_outline_color : String = _outline_color.to_html(true)
	var _func_formatted_string = (
		_func_label_preparation_text % [
			_bbcode_outline_size,
			_func_label_bbcode_friendly_outline_color,
			_bbcode_tornado_radius,
			_bbcode_tornado_frequency,
			_bbcode_tornado_connected,
			_bbcode_shake_rate,
			_bbcode_shake_level,
			_bbcode_shake_connected,
			_func_label_original_text
		]
	)
	
	text = _func_formatted_string
	
	if !_set_color_to_outline:
		set("theme_override_colors/default_color",
			Color(
				_current_color.r,
				_current_color.g,
				_current_color.b,
				_current_color.a
				)
			) 
	else:
		set("theme_override_colors/default_color",
			Color(
				_outline_color.r,
				_outline_color.g,
				_outline_color.b,
				_outline_color.a
				)
			)
	# End of handling BBCode stuff
	
	
	
	pass

# System function.
func _process(_delta: float) -> void:
	_ease_position_change(_position_ease_amount, _position_ease_exponent, _delta)
	pass

# In prog. - values can actually go below 0.0 this time, so I'll need new easing function code.
func _ease_position_change(
	_ease_amt : float,
	_ease_exp : float,
	_delta : float
	) -> void:
	
	# I need to redo this section.
	
	if (position != _desired_position) && _should_ease_into_position:
		
		# HANDLE VERTICAL POSITION STUFF; UP = -Y, DOWN = +Y
		if (position.y != _desired_position.y):
			
			# I think I found a much more obvious lerping equation; do:
			#   position = (pos1+(pos2-pos1)) * (easing stuff)
			# This covers all relevant conditions that I was going to code for.
			
			position.y = (
				position.y + (_desired_position.y - position.y) # What the final pos would be
				* ((1 - _position_ease_amount) ** _position_ease_exponent)
			)
			
			if abs(position.y + (_desired_position.y - position.y)) < 1.0:
				position.y = _desired_position.y
		
		
		if (position != _desired_position) && _should_ease_into_position:
			
			# HANDLE VERTICAL POSITION STUFF; UP = -Y, DOWN = +Y
			if (position.x != _desired_position.x):
				
				# I think I found a much more obvious lerping equation; do:
				#   position = (pos1+(pos2-pos1)) * (easing stuff)
				# This covers all relevant conditions that I was going to code for.
				
				position.x = (
					position.x + (_desired_position.x - position.x) # What the final pos would be
					* ((1 - _position_ease_amount) ** _position_ease_exponent)
				)
				
				if abs(position.x + (_desired_position.x - position.x)) < 1.0:
					position.x = _desired_position.x
		pass
	pass
