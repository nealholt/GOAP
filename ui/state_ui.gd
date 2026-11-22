class_name StateUI extends CanvasLayer

# Plug in the hero here to see its state
@export var hero:Hero

@onready var container: VBoxContainer = $VBoxContainer

var dict : Dictionary[String, StateLabel] = {}


func _process(_delta: float) -> void:
	if !is_instance_valid(hero):
		set_process(false)
		return
	# Reset all states to false
	for v:StateLabel in dict.values():
		v.set_status(false)
	# Parse state string
	if '' == hero.state_str: return
	var states:PackedStringArray = hero.state_str.split(' ')
	for state:String in states:
		# Add the state if it's never been seen before
		if !dict.has(state):
			add_state_label(state)
		# Set the state to true
		dict[state].set_status(true)


# Create a new state label with the given key, put it in the
# ui and add it to the dictionary.
func add_state_label(key:String) -> void:
	var packed :PackedScene = load("res://ui/state_label.tscn")
	var state_label:StateLabel = packed.instantiate()
	container.add_child(state_label)
	state_label.set_text(key)
	state_label.set_status(false)
	# Put label in dictionary
	dict[key] = state_label
