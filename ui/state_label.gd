class_name StateLabel extends HBoxContainer

@onready var color_rect: ColorRect = $ColorRect
@onready var label: Label = $Label

var status : bool = false

func set_status(new_status:bool) -> void:
	status = new_status
	if status:
		color_rect.color = Color.GREEN
		label.set('theme_override_colors/font_color', Color.WHITE)
	else:
		color_rect.color = Color.GRAY
		label.set('theme_override_colors/font_color', Color.GRAY)

func set_text(text:String) -> void:
	label.text = text
