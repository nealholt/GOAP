class_name StateUI extends CanvasLayer

@onready var container: VBoxContainer = $VBoxContainer

enum STATE_KEYS {IS_MOVING}

var dict : Dictionary[String, StateLabel]

func _ready() -> void:
	var packed :PackedScene = load("res://ui/state_label.tscn")
	var state_label:StateLabel
	for val:String in STATE_KEYS.keys():
		print(val)
		state_label = packed.instantiate()
		container.add_child(state_label)
		state_label.set_text(val)
		state_label.set_status(false)
		# Put label in dictionary
		dict[val] = state_label

func update_state(h:Hero) -> void:
	dict['IS_MOVING'].set_status(h.is_moving)
