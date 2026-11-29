class_name GOAPActionPlanner extends Node

@export var actions: Array[GOAPAction]
@export var goal_stack: Array[String] = []

var state:String = ''
var action_plan :Array[GOAPAction] = []


func _ready() -> void:
	generate_action_plan()


# "me" is the thing to update
func update(me:Node, delta:float) -> void:
	# Check that 'me' implements necessary methods
	if !me.has_method('get_state'):
		push_error('GOAPActionPlanner.update: Thing to be updated doesn\'t implement get_state()')
		return
	if !me.has_method('act'):
		push_error('GOAPActionPlanner.update: Thing to be updated doesn\'t implement act()')
		return
	
	# Create a new action plan when the state changes,
	@warning_ignore('unsafe_method_access') # one-time warning suppression
	var cur_state :String = me.get_state()
	if state != cur_state:
		state = cur_state
		generate_action_plan()
	
	# Stop early if no actions available
	if action_plan.is_empty():
		return
	
	# Act
	@warning_ignore('unsafe_method_access') # one-time warning suppression
	var result :GOAPAction.Result = me.act(action_plan[0].name, delta)
	
	# If we accomplished our goal, pop it off the stack
	if result == GOAPAction.Result.SUCCESS:
		var current_goal:String = get_current_goal()
		if action_plan[0].effects.has(current_goal):
			goal_stack.pop_back()
	
	# Create a new action plan if the current action
	# returns success or failure.
	if result != GOAPAction.Result.IN_PROGRESS:
		generate_action_plan()


func get_current_goal() -> String:
	return goal_stack[goal_stack.size()-1]


func get_current_action() -> String:
	if action_plan.is_empty():
		return ''
	else:
		return action_plan[0].name


func generate_action_plan() -> void:
	action_plan = find_shortest_path(
		actions,
		state.split(' '),
		get_current_goal()
	)
	print('New action plan for goal "'+get_current_goal()+'":')
	for a:GOAPAction in action_plan:
		print('   ',a.name)


# Breadth first search function through the actions from
# initial_state to desired_effect
func find_shortest_path(
		acts: Array[GOAPAction],
		initial_state: Array[String],
		desired_effect: String
	) -> Array[GOAPAction]:
	# Each queue entry contains the current world state and action path.
	var queue: Array[Dictionary] = []
	queue.append({
		"state": initial_state.duplicate(),
		"path": [] as Array[GOAPAction]
	})
	
	# Prevent revisiting world states.
	var visited: Dictionary = {}
	visited[str(initial_state)] = true
	
	while not queue.is_empty():
		var current: Dictionary = queue.pop_front()
		var stat: Array[String] = current["state"]
		var path: Array[GOAPAction] = current["path"]
		
		# Stop early if desired effect has been reached.
		if desired_effect in stat:
			return path
		
		# Explore every currently executable action.
		for action:GOAPAction in acts:
			var can_execute: bool = true
			
			for precondition: String in action.preconditions:
				if precondition not in stat:
					can_execute = false
					break
			
			if not can_execute:
				continue
			
			# Simulate the action's effects by adding them to
			# current state.
			var new_state: Array[String] = stat.duplicate()
			for effect: String in action.effects:
				if effect not in new_state:
					new_state.append(effect)
			
			# Skip states we've already visited.
			var state_key: String = str(new_state)
			if visited.has(state_key):
				continue
			# Mark the new state as visited
			visited[state_key] = true
			
			# Extend the action path.
			var new_path: Array[GOAPAction] = path.duplicate()
			new_path.append(action)
			queue.append({
				"state": new_state,
				"path": new_path
			})
	
	# No solution found.
	return []
