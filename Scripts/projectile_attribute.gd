class_name ProjectileAttribute extends Resource


@export var attribute_name: String
@export var parameters: Dictionary[String, Variant]
@export var tags: Array[String]


func get_parameter(key: String, default: Variant, throw_error := false) -> Variant:
	if key in parameters:
		return parameters[key]
	if throw_error:
		printerr("%s key not in attribute parameters (%s) for %s" % [key, parameters, attribute_name])
	return default
