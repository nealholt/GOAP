class_name GOAPAction extends Resource

@export var name:String
@export var preconditions: Array[String] = []
@export var effects: Array[String] = []

enum Result {IN_PROGRESS, SUCCESS, FAILED}
