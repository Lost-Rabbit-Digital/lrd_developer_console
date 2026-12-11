@tool
extends EditorPlugin

const CONSOLE_THEME : String = &"console/theme"
const CONSOLE_ENABLE_ON_RELEASE : String = &"console/enable_on_release_build"
## Whether ` (and Ctrl+`) opens the console; read by rabbit_console.gd as a bool.
const CONSOLE_TOGGLE_KEY : String = &"console/toggle_key"
## Console script run at start-up; read by rabbit_console.gd (autoexec_path). Empty turns it off.
const CONSOLE_AUTOEXEC_FILE : String = &"console/autoexec_file"
## Show push_error()/push_warning() and script errors in the console (Godot 4.5+).
const CONSOLE_CAPTURE_ENGINE_ERRORS : String = &"console/capture_engine_errors"
const AUTOLOAD_NAME := "Console"
const AUTOLOAD_PATH := "res://addons/rabbit_developer_console/rabbit_console.gd"


func _enter_tree():
	# Defaults equal their initial value, which Godot never writes to project.godot, so
	# registering them must not trigger a save (it would rewrite the file on every editor start).
	_register_setting(CONSOLE_THEME, "", {
		"name": CONSOLE_THEME,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_FILE,
		"hint_string": "*.tres",
	})
	_register_setting(CONSOLE_ENABLE_ON_RELEASE, false, {
		"name": CONSOLE_ENABLE_ON_RELEASE,
		"type": TYPE_BOOL,
	})
	_register_setting(CONSOLE_TOGGLE_KEY, true, {
		"name": CONSOLE_TOGGLE_KEY,
		"type": TYPE_BOOL,
	})
	_register_setting(CONSOLE_AUTOEXEC_FILE, "user://autoexec.txt", {
		"name": CONSOLE_AUTOEXEC_FILE,
		"type": TYPE_STRING,
	})
	_register_setting(CONSOLE_CAPTURE_ENGINE_ERRORS, true, {
		"name": CONSOLE_CAPTURE_ENGINE_ERRORS,
		"type": TYPE_BOOL,
	})

	# The plugin is usually switched on by editing project.godot (the LRD Addon Manager does
	# this), which never calls _enable_plugin(), so make sure the autoload exists on load too.
	if str(ProjectSettings.get_setting("autoload/" + AUTOLOAD_NAME, "")).is_empty():
		add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)
		# The editor only queues its own save, which never happens if it quits right away
		# (headless imports, CI), so save explicitly.
		ProjectSettings.save()


# The autoload is deliberately not removed in _exit_tree(): that also runs on editor quit and
# during command-line exports, where remove_autoload_singleton() can trip a CRASH_COND in
# remove_named_global_constant() (starbrew's Windows export aborted with SIGABRT / exit 134).
# It is removed only when the user actually disables the plugin.
func _disable_plugin():
	if _autoload_is_ours():
		remove_autoload_singleton(AUTOLOAD_NAME)


## True if the Console autoload points at this plugin's script (Godot 4.4+ may store it as a
## uid:// path), so disabling never removes a different "Console" singleton the game defines.
func _autoload_is_ours() -> bool:
	var path := str(ProjectSettings.get_setting("autoload/" + AUTOLOAD_NAME, "")).trim_prefix("*")
	if path.begins_with("uid://"):
		var id := ResourceUID.text_to_id(path)
		path = ResourceUID.get_id_path(id) if ResourceUID.has_id(id) else ""
	return path == AUTOLOAD_PATH


## Adds a project setting with its default if it's missing and shows it in Project Settings.
func _register_setting(setting_name : String, default_value : Variant, info : Dictionary) -> void:
	if not ProjectSettings.has_setting(setting_name):
		ProjectSettings.set_setting(setting_name, default_value)
	ProjectSettings.add_property_info(info)
	ProjectSettings.set_initial_value(setting_name, default_value)
	ProjectSettings.set_as_basic(setting_name, true)
