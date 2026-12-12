# Rabbit Developer Console

<img src="plugin_icon.png" width="64" height="64" alt="Rabbit Developer Console icon">

A Godot 4 in-game developer console with a Linux terminal theme. Press <kbd>~</kbd> to open it during gameplay and execute commands. Based on Jitspoe's original Developer Console addon.

**Requires Godot 4.3+**

[![Discord](https://img.shields.io/badge/Discord-Join%20Server-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/Y7caBf7gBj)

---

## Screenshots

![Parameter autocomplete over the 2D demo](screenshot_1.png)

![Chained commands and an alias](screenshot_2.png)

![Live watch overlay](screenshot_3.png)

More screenshots and an animated demo are in [`media/`](media/).

---

## Features

- **Terminal-style UI** — dark background, green text, bash-like prompt
- **30+ built-in commands** — scene management, audio, performance monitoring, node inspection, and more
- **Custom commands** — register your own commands from any script
- **Autocomplete** — press <kbd>Tab</kbd> to cycle through matching commands and parameters
- **Command history** — <kbd>Up</kbd>/<kbd>Down</kbd> arrows to recall previous input, persisted across sessions
- **Command chaining** — run several commands in one line with `;` (`pause; fps`); quote or escape (`\;`) a literal semicolon
- **Aliases** — `alias slowmo "timescale 0.25; fps"` or `Console.add_alias()`; words typed after an alias are appended
- **Autoexec** — `user://autoexec.txt` runs at start-up (aliases, cheats, test setup); `exec` scripts skip `#` and `//` comments
- **Watch overlay** — `watch <expression>` pins a live value (scene properties, `Engine`, autoloads) on screen, even with the console closed; `Console.add_watch()` takes a Callable too
- **Engine errors in the console** — `push_error()`, `push_warning()` and script errors show up in the console (Godot 4.5+; `console/capture_engine_errors`)
- **Font scaling** — <kbd>Ctrl</kbd>+scroll wheel to resize text on the fly
- **Fullscreen toggle** — <kbd>Ctrl</kbd>+<kbd>~</kbd> to expand the console
- **Custom themes** — set a `.tres` theme via Project Settings (`console/theme`)
- **Pause game** when console opens (optional)
- **Game input blocked while typing** — held actions are released and stray keys are consumed, so WASD doesn't move the player while you type (see [Game Input While the Console Is Open](#game-input-while-the-console-is-open))
- **Safe links** — only `http://` and `https://` links in console output can be opened
- **Locked in release builds** by default; opt in with the `console/enable_on_release_build` project setting
- **Optional toggle key** — set the `console/toggle_key` project setting to `false` to turn off <kbd>~</kbd> and <kbd>Ctrl</kbd>+<kbd>~</kbd>; the console then opens through `Console.toggle_console()`
- **LRD Profiler Debugger integration** — when the `LRDProfilerDebugger` autoload is present, a "Console" option is added to its radial debug menu

---

## Install

### Manual

1. Copy `addons/rabbit_developer_console/` into your project:
   ```
   your_project/
   └── addons/
       └── rabbit_developer_console/
           ├── plugin.cfg
           ├── rabbit_console_plugin.gd
           ├── rabbit_console.gd
           ├── builtin_commands.gd
           ├── demo_scenes/
           ├── GENERATE_DEBUG_COMMANDS.md
           └── LICENSE
   ```
2. **Project → Project Settings → Plugins** → enable **Rabbit Developer Console**
3. The `Console` autoload singleton is added automatically

---

## Usage

Press <kbd>~</kbd> (backtick/tilde) during gameplay to open the console.

### Key Bindings

| Key | Action |
|---|---|
| <kbd>~</kbd> | Toggle console |
| <kbd>Esc</kbd> | Close console |
| <kbd>Ctrl</kbd>+<kbd>~</kbd> | Toggle fullscreen console |
| <kbd>Tab</kbd> | Autocomplete (press again to cycle) |
| <kbd>;</kbd> | Separate chained commands (`create dvd 10; dvd speed 300`) |
| <kbd>Up</kbd> / <kbd>Down</kbd> | Navigate command history |
| <kbd>PageUp</kbd> / <kbd>PageDown</kbd> | Scroll output |
| <kbd>Ctrl</kbd>+Scroll | Adjust font size |

Type `help` for a categorized list of built-in commands, or `commands_list` for all commands with usage details.

### Built-in Commands

| Category | Commands |
|---|---|
| **General** | `quit`, `exit`, `clear`, `delete_history`, `help`, `commands`, `commands_list` |
| **Output** | `echo`, `echo_warning`, `echo_info`, `echo_error` |
| **Utility** | `calc <expr>` (`calc 10 / 4` prints `2.5`), `exec <script>`, `list_scripts`, `alias [name] [command line]`, `unalias <name>`, `watch [expression]`, `unwatch <expression\|all>` |
| **Display** | `fullscreen`, `halfscreen`, `transparency <0-100>` |
| **Time** | `timescale <speed>` |
| **Scene** | `pause`, `unpause`, `restart`, `reload`, `load_scene <path>`, `list_scenes`, `scene_info` |
| **Inspection** | `print_tree`, `print_node <path>`, `list_autoloads`, `engine_info` |
| **Performance** | `fps`, `mem`, `vsync [mode]`, `physics_toggle` |
| **Audio** | `mute`, `unmute`, `volume <0.0-1.0>`, `volume_up`, `volume_down`, `list_buses` |

---

## Adding Custom Commands

Register commands from any script that has access to the `Console` autoload:

```gdscript
func _ready() -> void:
    Console.add_command("god", _toggle_god, 0, 0, "Toggle god mode.")
    Console.add_command("give", _give_item, ["item_id", "count"], 1, "Give an item.")
    Console.add_command_autocomplete_list("give", PackedStringArray(["sword", "shield", "potion"]))

func _toggle_god() -> void:
    player.invincible = !player.invincible
    Console.print_info("God mode: %s" % ("ON" if player.invincible else "OFF"))

func _give_item(item_id: String, count: String) -> void:
    var amount := int(count) if count.is_valid_int() else 1
    Inventory.add(item_id, amount)
    Console.print_info("Gave %d x %s" % [amount, item_id])
```

### API Reference

```gdscript
# Add a command (arguments can be an Array of names or an int for legacy support)
Console.add_command(name: String, function: Callable, arguments = [], required: int = 0, description: String = "")

# Add a hidden command (won't appear in help or autocomplete)
Console.add_hidden_command(name: String, function: Callable, arguments = [], required: int = 0)

# Remove a command (call in _exit_tree if the node may be freed)
Console.remove_command(name: String)

# Add autocomplete suggestions for a command's parameters
Console.add_command_autocomplete_list(name: String, param_list: PackedStringArray)

# Aliases: a one-word name for a command line (may chain commands with ';')
Console.add_alias("tp", "teleport")        # "tp 10 20" runs "teleport 10 20"
Console.remove_alias("tp")

# Run a command line from code (chaining and aliases work; not added to history)
var ok: bool = Console.run_command("pause; fps")

# Watch overlay: a Callable, or an expression evaluated on the current scene
Console.add_watch("hp", func(): return player.health)
Console.add_watch("enemies", "get_tree().get_nodes_in_group('enemies').size()")
Console.remove_watch("hp")
Console.clear_watches()

# Output helpers (these render BBCode)
Console.print_line(text)
Console.print_error(text)
Console.print_warning(text)
Console.print_info(text)

# Untrusted text (player names, chat, network messages): print it literally, or escape it first
Console.print_plain(text)
Console.print_info("Joined: %s" % Console.escape_bbcode(player_name))

# Console control
Console.toggle_console()
Console.toggle_size()
Console.set_console_position(Console.ConsolePosition.FULL)  # FULL, BOTTOM, TOP, LEFT, RIGHT, corners
Console.set_bg_transparency(value)
Console.enable()
Console.disable()
Console.is_visible()
Console.pause_enabled = true  # Pause game when console opens
Console.font_size = 18        # Set font size (-1 = default)
```

### Signals

```gdscript
Console.console_opened       # Emitted when the console is shown
Console.console_closed       # Emitted when the console is hidden
Console.console_unknown_command(command: String)  # Emitted with the unrecognized first word
```

### Properties

```gdscript
Console.enabled: bool                   # Enable/disable the console
Console.enable_on_release_build: bool   # Allow console in release builds (takes effect immediately)
Console.pause_enabled: bool             # Pause the game while console is open
Console.block_game_input: bool          # Keep the game from reacting to typing (default true)
Console.font_size: int                  # Override font size (-1 for default)
Console.autoexec_path: String           # Script run at start-up (default user://autoexec.txt, "" = off)
Console.capture_engine_errors: bool     # Show engine errors/warnings in the console (Godot 4.5+)
Console.watch_refresh_interval: float   # Seconds between watch overlay refreshes (default 0.1)
```

### Scripts, Aliases and Autoexec

`exec <name>` runs `user://<name>.txt`, one command per line. Blank lines and lines starting with `#`
or `//` are skipped, and a line can chain commands with `;`. At start-up, after the first frame (so
the main scene's commands exist), the console runs `user://autoexec.txt` if it exists; change or
clear the path with the **Console → Autoexec File** project setting (`console/autoexec_file`).
Autoexec is skipped while the console is locked in a release build.

```text
# user://autoexec.txt
alias r restart
alias slowmo "timescale 0.25; fps"
watch Engine.get_frames_per_second()
```

### Watches

`watch <expression>` shows a GDScript expression's value in the top-right corner, refreshed ten times
a second, whether or not the console is open. The expression runs on the current scene, so its
properties and methods are available directly (`watch dvds.size()`), as are engine singletons
(`Engine`, `Input`, `OS`...) and autoloads by name. `watch` with no argument lists watches;
`unwatch <expression>` or `unwatch all` removes them.

### Engine Errors

On Godot 4.5+ the console registers a `Logger` so `push_error()`, `push_warning()`, script and
shader errors are printed in the console (with their file and line) while still going to the
Output panel and log file. Turn it off with **Console → Capture Engine Errors**
(`console/capture_engine_errors`) or `Console.capture_engine_errors = false` before the console
starts. On Godot 4.3/4.4 this feature is skipped.

### Untrusted Text and Links

`print_line()`, `print_info()`, `print_warning()` and `print_error()` render BBCode, so text that
didn't come from your own code (player names, chat, server messages, file contents) can restyle the
console or add clickable links. Print such text with `Console.print_plain(text)`, or wrap it in
`Console.escape_bbcode(text)` when mixing it into a formatted line. The console does the same for
what you type and for names it prints from the scene tree.

Clicking a link only opens it when it is an absolute `http://` or `https://` URL with a valid host.
`file://`, custom schemes (`steam://`, `ms-settings:` ...), bare paths and URLs with user-info
(`https://good.com@evil.com`) are refused with a warning instead of being passed to `OS.shell_open()`.

### Game Input While the Console Is Open

With `block_game_input` on (the default) the console, while open:

- **releases every input action** when it opens and again every frame, before any game script runs,
  so `Input.is_action_pressed()`, `get_axis()`, `get_vector()` and similar polling read nothing;
- **consumes keyboard and joypad events** the console didn't use (key releases, F-keys...) before the
  game's `_shortcut_input()`, `_unhandled_key_input()` and `_unhandled_input()` see them. Key presses
  typed into the input line are already taken by it.

Godot gives no way to hide events from every handler, so some things still see input while the
console is open:

- `_input()` callbacks in game nodes run before any GUI control gets the event;
- raw polling such as `Input.is_key_pressed()`, `Input.is_physical_key_pressed()`,
  `Input.is_mouse_button_pressed()` and `Input.get_joy_axis()`;
- `Input.is_action_just_released()` reports the release of an action the console let go.

Gate those on the console being open:

```gdscript
func _input(event: InputEvent) -> void:
    if Console.is_visible():
        return
    ...

func _ready() -> void:
    Console.console_opened.connect(func(): set_process_input(false))
    Console.console_closed.connect(func(): set_process_input(true))
```

Set `Console.block_game_input = false` to turn all of this off, or `Console.pause_enabled = true` to
pause the game while the console is open.

### Generating Debug Commands with AI

Using a coding agent? [`addons/rabbit_developer_console/SKILL.md`](addons/rabbit_developer_console/SKILL.md) teaches it this addon's API.

See [`GENERATE_DEBUG_COMMANDS.md`](addons/rabbit_developer_console/GENERATE_DEBUG_COMMANDS.md) (shipped inside the addon folder) for a ready-to-use prompt that automatically scans your project and generates a complete `debug_console_commands.gd` file with project-specific commands.

---

## Custom Theme

Set a custom `.tres` theme in **Project → Project Settings → Console → Theme**.

---

## Release Builds

In an export without the debug feature the console is locked: <kbd>~</kbd> does nothing,
`toggle_console()` keeps it closed, and the command history file is neither read nor written.
To ship the console in release builds, either:

- turn on **Project → Project Settings → Console → Enable On Release Build**
  (`console/enable_on_release_build`), or
- set `Console.enable_on_release_build = true` from game code (for example behind a cheat code).
  Setting it back to `false` closes and locks the console again.

`Console.enable()` / `Console.disable()` still work in any build, so the game always has the final say.

---

## Credits

Made by [Lost Rabbit Digital](https://lostrabbit.digital/) · [Discord](https://discord.gg/Y7caBf7gBj)

MIT — see [LICENSE](LICENSE)

## More from Lost Rabbit Digital
- [Spud Customs on Steam](https://store.steampowered.com/app/3291880/): our Godot game, which ships with this console
- [LRD NPC Bundle](https://lost-rabbit-digital.itch.io/lrd-npc-bundle): 3D NPCs that climb, vault, queue and do jobs (Godot 4.7+, paid)
- [LRD Living World Bundle](https://lost-rabbit-digital.itch.io/lrd-living-world-bundle): 64 km open-world terrain with wildlife (Godot 4.7+, paid)
- [All our Godot tools on itch.io](https://lost-rabbit-digital.itch.io)

---

<div align="center">

## Special Thanks

<br>

### A huge thank you to [jitspoe](https://github.com/jitspoe) and the [Godot Console](https://github.com/jitspoe/godot-console) project!

This plugin was built upon and inspired by their fantastic work.
Their open-source developer console laid the foundation that made this project possible.

If you're looking for the original, check it out:

[![jitspoe/godot-console](https://img.shields.io/badge/GitHub-jitspoe%2Fgodot--console-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/jitspoe/godot-console)

<br>

</div>
