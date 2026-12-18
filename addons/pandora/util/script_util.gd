extends Node

const PandoraEntityScript = preload("res://addons/pandora/model/entity.gd")

## In a running game: script path -> the class create_entity_from_script instantiates for it. Resolving a class
## (load + two get_script_method_list() calls) costs far more than making the entity, and a project
## usually asks for the same few category scripts once per entity when its data loads.
## Not cached in the editor, where a script can change underneath.
static var _class_cache: Dictionary = {}


static func create_entity_from_script(
	path: String, id: String, name: String, icon_path: String, category_id: String
):
	var entity = _resolve_class(path).new()
	entity.init_entity(id, name, icon_path, category_id)
	return entity


## Forgets all resolved classes, so the next create_entity_from_script() resolves them again.
static func clear_class_cache() -> void:
	_class_cache.clear()


## The script to instantiate for path: the script itself when it is a valid PandoraEntity with the right
## init_entity() signature, else PandoraEntity (with a warning).
static func _resolve_class(path: String) -> GDScript:
	var cache := not Engine.is_editor_hint()
	if cache and _class_cache.has(path):
		return _class_cache[path]
	var resolved := _check_class(path)
	if cache:
		_class_cache[path] = resolved
	return resolved


static func _check_class(path: String) -> GDScript:
	var clazz := _get_entity_class(path)
	var new_method = _find_first_method_of_script(clazz, "init_entity")
	if not new_method.has("args"):
		push_warning("ERROR - Pandora is unable to correctly resolve new() method.")
		return PandoraEntityScript
	var expected_method = _find_first_method_of_script(PandoraEntityScript, "init_entity")
	if new_method["args"].size() != expected_method["args"].size():
		push_warning(
			(
				"init_entity() method has incorrect signature! Requires "
				+ str(expected_method["args"].size())
				+ " arguments - defaulting to PandoraEntity instead."
			)
		)
		return PandoraEntityScript
	var probe = clazz.new()
	var ok: bool = probe is PandoraEntity
	if probe is Node:
		probe.free()
	if not ok:
		push_warning(
			"Script '" + path + "' must extend PandoraEntity - defaulting to PandoraEntity instead."
		)
		return PandoraEntityScript
	return clazz


static func _get_entity_class(path: String) -> GDScript:
	var EntityClass = load(path)
	if EntityClass == null or not EntityClass.can_instantiate():
		push_warning("Unable to find " + path + " - defaulting to PandoraEntity instead.")
		EntityClass = PandoraEntityScript
	return EntityClass


## searches for the first occurence of the method.
## methods can occur multiple times in the order of inheritance.
static func _find_first_method_of_script(script: GDScript, method_name: String) -> Dictionary:
	for method in script.get_script_method_list():
		if method.name == method_name:
			return method
	return {}
