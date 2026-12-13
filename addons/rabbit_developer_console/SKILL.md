---
name: rabbit-developer-console
description: Use when adding, changing or testing in-game developer console commands, aliases, watches or console output in a Godot 4 game that has the Rabbit Developer Console addon (addons/rabbit_developer_console, the `Console` autoload).
---

# Rabbit Developer Console

An in-game terminal for Godot 4.3+. Players (or developers) press <kbd>~</kbd> to open it and type
commands. It ships 30+ built-in commands (`help`, `fps`, `timescale`, `load_scene`, `watch`...) and
an API so the game can register its own. Everything goes through the `Console` autoload.

## Install and enable

1. Copy `addons/rabbit_developer_console/` into the project.
2. Enable **Rabbit Developer Console** in Project Settings > Plugins. The plugin adds the
   `Console` autoload (`res://addons/rabbit_developer_console/rabbit_console.gd`).
3. Check `project.godot` has `Console="*res://addons/rabbit_developer_console/rabbit_console.gd"`
   (or a `uid://` path) under `[autoload]`.

Project settings (Project Settings > Console): `console/theme`, `console/enable_on_release_build`,
`console/toggle_key`, `console/autoexec_file`, `console/capture_engine_errors`.

## Common tasks

### 1. Register a command

```gdscript
func _ready() -> void:
    Console.add_command("god", _toggle_god, 0, 0, "Toggle god mode.")
    # name, callable, argument names, required count, description, defaults for optional args
    Console.add_command("give", _give_item, ["item_id", "count"], 1, "Give an item.", ["", 1])

func _toggle_god() -> void:
    player.invincible = not player.invincible
    Console.print_info("God mode: %s" % ("ON" if player.invincible else "OFF"))

func _give_item(item_id: String, count: String) -> void:
    var amount := int(count) if count.is_valid_int() else 1
    Inventory.add(item_id, amount)
```

Arguments arrive as `String`. The handler must take exactly as many parameters as the argument
list declares; missing optional ones are filled from `defaults` (stringified, so `1` arrives as
`"1"`) or `""`. Words typed beyond the declared arguments are joined into the last one
(`give sword 3 extra` hands `count` the text `"3 extra"`), and fewer than `required` words print
an error and the handler is not called.

### 2. Multi-word commands

Name the command with underscores: `spawn_enemy` can be typed as `spawn enemy goblin`. The
console joins leading words with `_` and picks the longest registered match.

### 3. Parameter autocomplete

```gdscript
Console.add_command_autocomplete_list("give", PackedStringArray(["sword", "shield", "potion"]))
```

### 4. Hidden (cheat) commands and cleanup

```gdscript
Console.add_hidden_command("iddqd", _toggle_god)   # not in help or autocomplete

func _exit_tree() -> void:
    Console.remove_command("give")   # needed if this node is freed before the game quits
```

### 5. Print output

```gdscript
Console.print_line("plain [b]BBCode[/b] text")
Console.print_info("ok")
Console.print_warning("careful")
Console.print_error("failed")        # also makes run_command() return false
Console.print_plain(chat_message)    # untrusted text, shown literally
Console.print_info("Joined: %s" % Console.escape_bbcode(player_name))
```

### 6. Run commands from code, aliases

```gdscript
var ok: bool = Console.run_command("pause; fps")   # chaining and aliases work, no history
Console.add_alias("tp", "teleport")                # "tp 10 20" runs "teleport 10 20"
Console.remove_alias("tp")
```

### 7. Live watch overlay

```gdscript
Console.add_watch("hp", func(): return player.health)
Console.add_watch("enemies", "get_tree().get_nodes_in_group('enemies').size()")
Console.remove_watch("hp")
Console.clear_watches()
```

String expressions run with the current scene as base; `$Node` syntax is not valid there, use
`get_node('Node')`.

### 8. Open, close, react

```gdscript
Console.toggle_console()
Console.set_console_position(Console.ConsolePosition.FULL)
Console.pause_enabled = true
Console.console_opened.connect(func(): set_process_input(false))
Console.console_closed.connect(func(): set_process_input(true))
if Console.is_visible():
    return
```

### 9. Autoexec

`user://autoexec.txt` runs after the first frame (so the main scene's commands exist). One
command per line, `#` and `//` lines skipped. `exec <name>` runs `user://<name>.txt`.

### 10. Generate a full debug command file

`GENERATE_DEBUG_COMMANDS.md` in this folder is a prompt that scans a project and writes a
`debug_console_commands.gd`. Follow it when asked for "a set of debug commands for this game".

## Verify headless

From game code or a test, build the commands and drive them through `run_command()`:

```gdscript
assert(Console.run_command("give sword 3"))
assert(not Console.run_command("nosuchcommand"))
```

`run_command()` returns false when a command is unknown, is missing a required argument or calls
`print_error()`. It returns **true** when the handler could not be called at all (see the first
gotcha below), so also assert the handler's effect, not just the return value.

A `-s` SceneTree script cannot name the autoload at compile time (`Identifier not found: Console`).
Wait a frame and fetch it: `var console: Node = root.get_node("Console")`.

In the addon's own repo, tests are gdUnit4 (the run ends `Overall Summary: N test cases | 0 errors | 0 failures`):

```bash
godot --headless --path . --import
godot --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests/unit --ignoreHeadlessMode -c
```

## Gotchas

- Handler parameter count must match the declared arguments or `callv()` fails. Type handler
  parameters as `String` (or untyped) and convert yourself; `int` parameters will not bind. A
  failed call is a silent no-op: nothing is logged, nothing runs, and `run_command()` still
  returns true. Check a new command by typing it and looking for its effect.
- A registered command beats an alias of the same name.
- Locked in release (non-debug) exports by default: <kbd>~</kbd> does nothing and history is not
  saved. Set `console/enable_on_release_build` or `Console.enable_on_release_build = true` to ship it.
- `Console.enable()` / `Console.disable()` work in any build.
- With `block_game_input` (default true) actions are released while typing, but `_input()`
  callbacks and raw polling (`Input.is_key_pressed()`) still see keys: gate them on
  `Console.is_visible()`.
- Engine errors are mirrored into the console only on Godot 4.5+.
- Only `http://` and `https://` links in console output can be clicked open.
- Do not edit `rabbit_console.gd` to add game commands; register them from the game.
