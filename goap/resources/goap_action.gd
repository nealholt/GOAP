class_name GOAPAction extends Resource

@export var name:String
@export var preconditions: Array[String] = []
@export var effects: Array[String] = []

enum Result {IN_PROGRESS, SUCCESS, FAILED}

func act(hero:Hero, delta:float) -> Result:
	
	if name.begins_with('find_'):
		#hero.random_walk(delta)
		#hero.random_walk_v2(delta) # reflect off walls
		hero.deterministic_walk(delta) # only turn left
		return Result.IN_PROGRESS
	
	elif name.begins_with('pickup_'):
		# Get the remainder of the string after the underscore
		var item_name :String = name.split("_")[1]
		return hero.pickup_item(item_name, delta)
	
	elif name.begins_with('goto_'):
		# Get the remainder of the string after the underscore
		var item_name :String = name.split("_")[1]
		return hero.goto_item(item_name, delta)
	
	elif name.begins_with('flee_'):
		# Get the remainder of the string after the underscore
		var item_name :String = name.split("_")[1]
		return hero.flee_item(item_name, delta)
	
	else:
		push_error('GOAPAction "'+name+'" has no associated action.')
		return Result.FAILED
