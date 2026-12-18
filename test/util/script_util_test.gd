# GdUnit generated TestSuite
class_name ScriptUtilTest
extends GdUnitTestSuite

const __source = "res://addons/pandora/util/script_util.gd"
const ScriptUtil = preload("res://addons/pandora/util/script_util.gd")

const MOCK_ENTITY_PATH = "res://mock/custom_mock_entity.gd"
const NON_ENTITY_PATH = "res://mock/non-entity.gd"
const INVALID_PATH = "res://does-not-exist.gd"


func before_test() -> void:
	ScriptUtil.clear_class_cache()


func after_test() -> void:
	ScriptUtil.clear_class_cache()


func test_valid_script_resolves_to_that_script() -> void:
	var entity = ScriptUtil.create_entity_from_script(MOCK_ENTITY_PATH, "1", "Mock", "", "9")
	assert_object(entity).is_instanceof(CustomMockEntity)
	assert_that(entity.get_script()).is_equal(load(MOCK_ENTITY_PATH))
	assert_that(entity.get_entity_id()).is_equal("1")
	assert_that(entity.get_entity_name()).is_equal("Mock")
	assert_that(entity.get_category_id()).is_equal("9")


func test_repeated_calls_use_the_same_class_and_init_each_entity() -> void:
	var first = ScriptUtil.create_entity_from_script(MOCK_ENTITY_PATH, "1", "One", "", "9")
	var second = ScriptUtil.create_entity_from_script(MOCK_ENTITY_PATH, "2", "Two", "", "8")
	assert_that(second.get_script()).is_equal(first.get_script())
	assert_object(second).is_not_same(first)
	assert_that(first.get_entity_id()).is_equal("1")
	assert_that(first.get_entity_name()).is_equal("One")
	assert_that(first.get_category_id()).is_equal("9")
	assert_that(second.get_entity_id()).is_equal("2")
	assert_that(second.get_entity_name()).is_equal("Two")
	assert_that(second.get_category_id()).is_equal("8")


func test_class_is_resolved_once_per_path_in_a_game() -> void:
	if Engine.is_editor_hint():
		return
	assert_dict(ScriptUtil._class_cache).is_empty()
	ScriptUtil.create_entity_from_script(MOCK_ENTITY_PATH, "1", "One", "", "9")
	ScriptUtil.create_entity_from_script(MOCK_ENTITY_PATH, "2", "Two", "", "9")
	assert_dict(ScriptUtil._class_cache).contains_keys([MOCK_ENTITY_PATH])
	assert_int(ScriptUtil._class_cache.size()).is_equal(1)
	ScriptUtil.clear_class_cache()
	assert_dict(ScriptUtil._class_cache).is_empty()


func test_missing_script_falls_back_to_pandora_entity() -> void:
	for i in 2:
		var entity = ScriptUtil.create_entity_from_script(INVALID_PATH, str(i), "Name", "", "9")
		assert_that(entity.get_script()).is_equal(ScriptUtil.PandoraEntityScript)
		assert_that(entity.get_entity_id()).is_equal(str(i))
		assert_that(entity.get_category_id()).is_equal("9")


func test_script_not_extending_pandora_entity_falls_back() -> void:
	for i in 2:
		var entity = ScriptUtil.create_entity_from_script(NON_ENTITY_PATH, str(i), "Name", "", "9")
		assert_that(entity.get_script()).is_equal(ScriptUtil.PandoraEntityScript)
		assert_that(entity.get_entity_name()).is_equal("Name")

