class_name DebugModeController extends Node


const DEBUG_PREFS_FILE: String = "res://Debug/debug.dat"
const DEBUG_RES_RES: String = "res://Debug/resource.tres"
const DEBUG_USER_RES: String = "user://Data/Debug/resource.tres"

enum SkipLoad {
	NONE,
	FADE_IN,
	MENU,
	TUTORIAL
}

var debug_save: DebugSave = null


func _ready() -> void:
	var res_path: String
	res_path = DEBUG_RES_RES if OS.has_feature("editor") else DEBUG_USER_RES
	DirAccess.make_dir_recursive_absolute(res_path.trim_suffix("resource.tres"))
	if ResourceLoader.exists(res_path):
		debug_save = load(res_path) as DebugSave
	else:
		debug_save = DebugSave.new()
		ResourceSaver.save(debug_save, res_path)
	
	if debug_save != null:
		initial_debug_save()


func log_message(message: String, source: String = "") -> void:
	if not debug_save.debug_active:
		return
	if not source.is_empty():
		message = ("[%s] " % source) + message
	print(message)


func initial_debug_save() -> void:
	if not debug_save.debug_active: return
	log_message("Debug active!", "DM")
	
	if get_tree().current_scene.name == &"FadeIn":
		if debug_save.go_to_test:
			var path: String
			if debug_save.user_id.is_empty():
				path = "res://Scenes/test.tscn"
			else:
				path = "res://Scenes/TestScenes/%s_test.tscn" % debug_save.user_id
			get_tree().change_scene_to_file.call_deferred(path)
		else:
			match debug_save.skip_load:
				SkipLoad.NONE:
					pass
				SkipLoad.FADE_IN:
					get_tree().change_scene_to_file.call_deferred("res://Scenes/main_menu.tscn")
				SkipLoad.MENU:
					get_tree().change_scene_to_file.call_deferred("res://Scenes/prologue.tscn")
	
	if not debug_save.window_size_override.is_zero_approx():
		get_window().size = debug_save.window_size_override
		get_window().move_to_center()
