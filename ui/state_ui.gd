class_name StateUI extends CanvasLayer

# Plug in the hero here to see its state
@export var hero:Hero

@onready var container: VBoxContainer = $VBoxContainer

var dict : Dictionary[String, StateLabel] = {
	'IS_MOVING':null
}

func _ready() -> void:
	var packed :PackedScene = load("res://ui/state_label.tscn")
	var state_label:StateLabel
	for key:String in dict.keys():
		state_label = packed.instantiate()
		container.add_child(state_label)
		state_label.set_text(key)
		state_label.set_status(false)
		# Put label in dictionary
		dict[key] = state_label

func _process(_delta: float) -> void:
	if !is_instance_valid(hero):
		set_process(false)
		return
	dict['IS_MOVING'].set_status(hero.is_moving)
