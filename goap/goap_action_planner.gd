class_name GOAPActionPlanner extends Node

@export var actions: Array[GOAPAction]
@export var goal_stack: Array[String] = []

var state:String = ''
var action_plan :Array[GOAPAction] = []


func _ready() -> void:
	generate_action_plan()


func update(hero:Hero, delta:float) -> void:
	# Create a new action plan when the state changes,
	var cur_state :String = hero.get_state()
	if state != cur_state:
		state = cur_state
		generate_action_plan()
	# Stop early if no actions available
	if action_plan.is_empty():
		return
	# Act
	var result :GOAPAction.Result = action_plan[0].act(hero, delta)
	# Create a new action plan if the current action
	# returns success or failure.
	if result != GOAPAction.Result.IN_PROGRESS:
		# If we accomplished our goal, pop it off the stack
		if result == GOAPAction.Result.SUCCESS:
			var current_goal:String = get_current_goal()
			if action_plan[0].effects.has(current_goal):
				goal_stack.pop_back()
		generate_action_plan()


func get_current_goal() -> String:
	return goal_stack[goal_stack.size()-1]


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




# Some of the source code and much of the inspiration for
# this script comes from here:
# https://github.com/RodZill4/godot-goap

#var state_atoms :Array[String] = []
#var actions :Array[Action] = []

#class State:
	#var value: int
	#var mask: int
	#
	#func _init(v, m):
		#value = v
		#mask = m
	#
	#func equals(state):
		#return value == state.value and mask == state.mask
	#
	#func check(condition):
		#return (condition.mask & mask) == condition.mask and (value & condition.mask) == condition.value
	#
	#func apply(effect):
		#return get_script().new((value & mask & (~effect.mask)) | (effect.value & effect.mask), mask | effect.mask)
	#
	#func tostring(atoms = null):
		#if atoms != null:
			#var rv = PackedStringArray()
			#for i in range(atoms.size()):
				#if mask & (1 << i) != 0:
					#if value & (1 << i) == 0:
						#rv.append("!"+atoms[i])
					#else:
						#rv.append(atoms[i])
			#return " ".join(rv)
		#else:
			#return "("+str(value)+", "+str(mask)+")"

#class Action:
	#var name: String
	#var preconditions: State
	#var effect: State
	#var cost: float
	#
	#func _init(n, p, e, c):
		#name = n
		#preconditions = p
		#effect = e
		#cost = c
	#
	#func tostring(atoms = null):
		#return name +"("+preconditions.tostring(atoms)+", "+effect.tostring(atoms)+", "+str(cost)+")"

#class AStarNode:
	#var state: State
	#var previous: int
	#var last_action
	#var cost: float
	#
	#func _init(s, p, la, c):
		#state = s
		#previous = p
		#last_action = la
		#cost = c


#func _ready():
	#parse_actions()

#func state_index(n: String):
	#var rv = state_atoms.find(n)
	#if rv == -1:
		#rv = state_atoms.size()
		#state_atoms.append(n)
	#return rv

#func parse_state(string: String) -> State:
	#var value = 0
	#var mask = 0
	#var regex = RegEx.new()
	#regex.compile("!?[\\w\\d_]+")
	#for m in regex.search_all(string):
		#var n = m.get_string()
		#var v = true
		#if n[0] == "!":
			#v = false
			#n = n.right(1)
		#var rv = 1 << state_index(n)
		#mask |= rv
		#if v:
			#value |= rv
	#return State.new(value, mask)

#func clear_actions():
	#state_atoms = []
	#actions = []

#func add_action(action_name, preconditions, effect, cost):
	#var action = Action.new(action_name, parse_state(preconditions), parse_state(effect), cost)
	#actions.append(action)

#func parse_actions(sort_atoms : bool = false, keep_atoms = false):
	#if !keep_atoms:
		#state_atoms = []
	#actions = []
	#for a in get_children():
		#add_action(a.name, a.preconditions, a.effect, a.cost)
	#if !keep_atoms and sort_atoms:
		#state_atoms.sort()
		#actions = []
		#for a in get_children():
			#add_action(a.name, a.preconditions, a.effect, a.cost)

#func plan(state, goal) -> Array:
	#return plan_from_states(parse_state(state), parse_state(goal))

#func plan_from_states(state : State, goal : State) -> Array:
	#var nodes = []
	#var ends = []
	#nodes.append(AStarNode.new(state, 0, null, 0))
	#astar(nodes, ends, goal, 0)
	#var best_cost = 100000
	#var best_end = null
	#for e in ends:
		#if nodes[e].cost < best_cost:
			#best_end = e
			#best_cost = nodes[e].cost
	#var plan = []
	#if best_end != null:
		#var i = best_end
		#while nodes[i].last_action != null:
			#var actions = nodes[i].last_action.split(" ")
			#for j in actions.size():
				#plan.insert(j, actions[j])
			#i = nodes[i].previous
	#return plan

#func fix_nodes_cost(nodes, index_list, difference):
	#for i in index_list:
		#nodes[i].cost -= difference
	#var new_index_list = []
	#for i in nodes.size():
		#if index_list.find(nodes[i].previous) != -1:
			#new_index_list.append(i)
	#if !new_index_list.is_empty():
		#fix_nodes_cost(nodes, new_index_list, difference)

#func state_to_string(s):
	#return s.tostring(state_atoms)

#func astar(nodes, ends, goal, index):
	##print("Starting from node "+str(index))
	#var node = nodes[index]
	#for a in actions:
		##print(a.tostring(state_atoms))
		#if node.state.check(a.preconditions):
			#var next_state = node.state.apply(a.effect)
			#var cost = node.cost + a.cost
			#var found = false
			##print("  "+a.name+"("+state_to_string(a.preconditions)+", "+state_to_string(a.effect)+") -> "+state_to_string(next_state))
			#for n in range(nodes.size()):
				#if nodes[n].state.equals(next_state):
					#found = true
					#if nodes[n].cost > cost:
						##print("Found better cost for node "+str(n))
						#nodes[n].last_action = a.name
						#nodes[n].previous = index
						#fix_nodes_cost(nodes, [n], nodes[n].cost - cost)
					#break
			#if !found:
				#nodes.append(AStarNode.new(next_state, index, a.name, cost))
				#if next_state.check(goal):
					#ends.append(nodes.size()-1)
				#else:
					#astar(nodes, ends, goal, nodes.size()-1)
