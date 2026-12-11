## Unit tests for command chaining, aliases, exec/autoexec scripts, the watch overlay and engine
## error capture. Each test builds its own console instance with a throwaway history file.
extends GdUnitTestSuite

const ConsoleScript := preload("res://addons/rabbit_developer_console/rabbit_console.gd")
const HISTORY := "user://test_features_history.txt"
const SCRIPT_FILE := "user://test_features_script.txt"
const AUTOEXEC_FILE := "user://test_features_autoexec.txt"

var calls: Array = []


func before_test() -> void:
	calls.clear()


func after_test() -> void:
	for f in [HISTORY, SCRIPT_FILE, AUTOEXEC_FILE]:
		DirAccess.remove_absolute(f)


func _make_console(autoexec := "") -> Node:
	var console := ConsoleScript.new()
	console.history_file_path = HISTORY
	console.autoexec_path = autoexec
	add_child(auto_free(console))
	console.add_command("note", func(text: String) -> void: calls.append(text), ["text"], 0)
	return console


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


# ---- Chaining ----

func test_split_command_chain_respects_quotes_and_escapes() -> void:
	var console := _make_console()
	assert_array(Array(console.split_command_chain("a 1; b 2 ;; c"))).is_equal(["a 1", "b 2", "c"])
	assert_array(Array(console.split_command_chain("echo \"x; y\"; b"))).is_equal(["echo \"x; y\"", "b"])
	assert_array(Array(console.split_command_chain("echo x\\; y"))).is_equal(["echo x\\; y"])


func test_chained_commands_run_in_order_with_one_history_entry() -> void:
	var console := _make_console()
	console._on_text_entered("note one; note two;note three")
	assert_array(calls).is_equal(["one", "two", "three"])
	assert_str(console.console_history.back()).is_equal("note one; note two;note three")


func test_escaped_semicolon_is_passed_literally() -> void:
	var console := _make_console()
	console._on_text_entered("note a\\;b")
	assert_array(calls).is_equal(["a;b"])


func test_chain_keeps_running_after_an_unknown_command_and_restores_input() -> void:
	var console := _make_console()
	console._on_text_entered("nosuchcommand; note after")
	assert_array(calls).is_equal(["after"])
	assert_str(console.line_edit.text).is_equal("nosuchcommand; note after")


func test_run_command_reports_errors_without_touching_history() -> void:
	var console := _make_console()
	var before: int = console.console_history.size()
	assert_bool(console.run_command("note hi")).is_true()
	assert_bool(console.run_command("nosuchcommand")).is_false()
	assert_int(console.console_history.size()).is_equal(before)
	assert_array(calls).is_equal(["hi"])


func test_calc_still_gets_raw_text_inside_a_chain() -> void:
	var console := _make_console()
	console._on_text_entered("calc 10 / 4; note done")
	assert_str(console.rich_label.get_parsed_text()).contains("2.5")
	assert_array(calls).is_equal(["done"])


func test_dropdown_completes_the_last_command_of_a_chain() -> void:
	var console := _make_console()
	var matches: Array = console._get_dropdown_matches("note a; unal")
	assert_array(matches).contains(["note a; unalias"])
	assert_array(console._split_chain_prefix("pause; vsync ")).is_equal(["pause; ", "vsync "])


# ---- Aliases ----

func test_alias_api_expands_and_appends_arguments() -> void:
	var console := _make_console()
	console.add_alias("n", "note")
	console._on_text_entered("n hello")
	assert_array(calls).is_equal(["hello"])


func test_alias_command_with_quoted_chain() -> void:
	var console := _make_console()
	console._on_text_entered("alias both \"note x; note y\"")
	assert_str(console.console_aliases["both"]).is_equal("note x; note y")
	console._on_text_entered("both")
	assert_array(calls).is_equal(["x", "y"])
	console._on_text_entered("unalias both")
	assert_bool(console.console_aliases.has("both")).is_false()


func test_command_wins_over_alias_with_same_name() -> void:
	var console := _make_console()
	console.add_alias("note", "echo shadowed")
	console._on_text_entered("note real")
	assert_array(calls).is_equal(["real"])


func test_recursive_alias_stops_with_an_error() -> void:
	var console := _make_console()
	console.add_alias("loop", "loop")
	assert_bool(console.run_command("loop")).is_false()
	assert_str(console.rich_label.get_parsed_text()).contains("nested too deep")


func test_add_alias_rejects_bad_names() -> void:
	var console := _make_console()
	console.add_alias("two words", "note")
	console.add_alias("", "note")
	assert_bool(console.console_aliases.is_empty()).is_true()


# ---- exec and autoexec ----

func test_exec_skips_comments_and_does_not_fill_history() -> void:
	var console := _make_console()
	_write(SCRIPT_FILE, "# comment\n\n// another\nnote a; note b\n  note c  \n")
	var before: int = console.console_history.size()
	console._on_text_entered("exec test_features_script")
	assert_array(calls).is_equal(["a", "b", "c"])
	assert_int(console.console_history.size()).is_equal(before + 1)


func test_autoexec_runs_after_first_frame() -> void:
	_write(AUTOEXEC_FILE, "note boot\nalias q note quick\n")
	var console := _make_console(AUTOEXEC_FILE)
	assert_array(calls).is_empty()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(calls).is_equal(["boot"])
	assert_str(console.console_aliases.get("q", "")).is_equal("note quick")


func test_autoexec_missing_or_disabled_does_nothing() -> void:
	var console := _make_console("user://does_not_exist_autoexec.txt")
	assert_bool(console.run_autoexec()).is_false()
	console.autoexec_path = ""
	assert_bool(console.run_autoexec()).is_false()


# ---- Watches ----

func test_watch_callable_and_expression() -> void:
	var console := _make_console()
	var value := [5]
	console.add_watch("val", func() -> int: return value[0])
	console.add_watch("sum", "1 + 2")
	assert_str(console.get_watch_text("val")).is_equal("5")
	assert_str(console.get_watch_text("sum")).is_equal("3")
	assert_bool(console._watch_panel.visible).is_true()
	value[0] = 9
	console._refresh_watches()
	assert_str(console._watch_label.text).contains("val: 9")
	assert_str(console._watch_label.text).contains("sum: 3")


func test_watch_expression_can_use_singletons_and_autoloads() -> void:
	var console := _make_console()
	console.add_watch("scale", "Engine.time_scale")
	assert_str(console.get_watch_text("scale")).is_equal(str(Engine.time_scale))
	console.add_watch("ac", "Console.name")
	assert_str(console.get_watch_text("ac")).is_equal("Console")


func test_watch_bad_expression_shows_error_text() -> void:
	var console := _make_console()
	console.add_watch("bad", "no_such_thing.foo")
	assert_str(console.get_watch_text("bad")).starts_with("<error")


func test_watch_commands_add_list_and_remove() -> void:
	var console := _make_console()
	console._on_text_entered("watch 2 * 21")
	assert_array(Array(console.get_watch_labels())).is_equal(["2 * 21"])
	assert_str(console.get_watch_text("2 * 21")).is_equal("42")
	console._on_text_entered("unwatch 2 * 21")
	assert_bool(console.get_watch_labels().is_empty()).is_true()
	assert_bool(console._watch_panel.visible).is_false()
	console._on_text_entered("watch 1 +")
	assert_bool(console.get_watch_labels().is_empty()).is_true()


func test_unwatch_all_clears_everything() -> void:
	var console := _make_console()
	console.add_watch("a", "1")
	console.add_watch("b", "2")
	console._on_text_entered("unwatch all")
	assert_bool(console.get_watch_labels().is_empty()).is_true()


# ---- Engine error capture ----

func test_engine_errors_print_escaped_into_console() -> void:
	var console := _make_console()
	console._on_engine_error("bad [url=x]thing[/url]", "res://a.gd", 12, 0)
	console._on_engine_error("careful", "", 0, 1)
	var text: String = console.rich_label.get_parsed_text()
	assert_str(text).contains("ERROR: bad [url=x]thing[/url] (res://a.gd:12)")
	assert_str(text).contains("WARNING: careful")


func test_engine_logger_is_installed_when_supported() -> void:
	var console := _make_console()
	if not ClassDB.class_exists(&"Logger"):
		assert_object(console._engine_logger).is_null()
		return
	assert_object(console._engine_logger).is_not_null()
	# Drive the generated logger directly instead of push_error() (which the test runner reports).
	console._engine_logger._log_error("fn", "res://b.gd", 3, "code", "from logger", false, 0, [])
	await get_tree().process_frame
	assert_str(console.rich_label.get_parsed_text()).contains("ERROR: from logger (res://b.gd:3)")
	remove_child(console)
	assert_object(console._engine_logger).is_null()
