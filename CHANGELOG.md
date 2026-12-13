# Changelog

All notable changes to the Rabbit Developer Console addon are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the addon uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- `SKILL.md` (the agent guide) now says what the dispatcher does with extra and missing words,
  that defaults arrive as strings, and that a handler whose parameters do not bind (an
  `int`-typed parameter, a wrong parameter count) is a silent no-op that `run_command()` still
  reports as success. It also shows how to fetch the autoload from a headless `-s` script.

## [1.4.1] - 2026-12-11

### Removed
- The built-in `discord` command. It printed our Discord link inside your players' games; the
  console now ships no links or promotion. The link stays in the README.

## [1.4.0] - 2026-12-11

### Added
- Command chaining: separate commands with `;` (`create dvd 10; dvd speed 300`). Quoted or
  escaped (`\;`) semicolons are kept. Tab completion and the dropdown complete the last command.
- Aliases: `alias [name] [command line]`, `unalias <name>`, and `Console.add_alias()` /
  `remove_alias()`. Words typed after an alias are appended; registered commands win over
  aliases; self-referencing aliases stop with an error.
- Autoexec: `user://autoexec.txt` runs after the first frame (`console/autoexec_file` project
  setting, `Console.autoexec_path`; empty turns it off). Not run in locked release builds.
- `exec` scripts skip blank lines and `#` / `//` comments, accept chained commands, accept an
  optional `.txt` suffix, and no longer add their lines to the command history.
- Watch overlay: `watch [expression]`, `unwatch <expression|all>`, and `Console.add_watch()`
  (Callable or expression), `remove_watch()`, `clear_watches()`. Expressions run on the current
  scene and can use engine singletons and autoloads.
- Engine errors and warnings (`push_error()`, `push_warning()`, script errors) are shown in the
  console on Godot 4.5+ through a `Logger` (`console/capture_engine_errors`, default on).
- `Console.run_command(line, echo)` runs a command line from code and reports success.

### Changed
- The plugin is listed as **Rabbit Developer Console** (was "Developer Console") in
  Project Settings → Plugins.

## [1.3.0] - 2026-12-11

### Added
- `console/toggle_key` project setting (default `true`). Set it to `false` to turn off the
  <kbd>~</kbd> and <kbd>Ctrl</kbd>+<kbd>~</kbd> shortcuts and open the console through
  `Console.toggle_console()` instead. It now shows under **Project Settings → Console**.
- A "Console" entry in the LRD Profiler Debugger's radial debug menu when the
  `LRDProfilerDebugger` autoload is present (skipped in locked release builds).
- `Console.add_command()` accepts a `PackedStringArray` for `arguments`; unsupported argument
  types report an error instead of silently registering nothing.
- `LICENSE` and `GENERATE_DEBUG_COMMANDS.md` now live inside `addons/rabbit_developer_console/`,
  so they travel with the addon.

### Fixed
- A shorthand alias (e.g. `tree` for `print tree`) no longer matches a command named after only
  part of its expansion, which leaked the alias into the arguments.
- `add_hidden_command()` no longer crashes when the command failed to register.
- The editor plugin no longer rewrites `project.godot` on every editor start.

### Changed
- GitHub / Asset Library ZIPs contain only the addon folder; the demo project, tests and the
  vendored gdUnit4 and LRD Profiler Debugger add-ons are left out.

## [1.2.1] - 2026-11-10

### Changed
- Console history is routed through lrd_run_log's `LRDUserPaths` when present, so test runs
  don't touch the real `user://console_history.txt`.

## [1.2.0] - 2026-11-08

Safe links (only `http(s)://` opens), `escape_bbcode()` / `print_plain()` for untrusted text,
`block_game_input` to keep the game from reading keys typed into the console, calculator-style
`calc` division and multi-word command completion in the dropdown.

## [1.1.0] - 2026-11-07

Working release-build lock with the `console/enable_on_release_build` opt-in, the `Console`
autoload persisted to `project.godot`, parser whitespace/escape fixes, Godot 4.7 support and a
gdUnit4 test suite.

## [1.0.x] - 2026-03 to 2026-08

Initial releases, based on jitspoe's Godot Console: terminal-style UI, built-in commands,
custom commands, autocomplete, history and themes.

[1.4.0]: https://github.com/Lost-Rabbit-Digital/lrd_developer_console/compare/7c33656...HEAD
[1.3.0]: https://github.com/Lost-Rabbit-Digital/lrd_developer_console/compare/5219506...7c33656
[1.2.1]: https://github.com/Lost-Rabbit-Digital/lrd_developer_console/commit/5219506
[1.2.0]: https://github.com/Lost-Rabbit-Digital/lrd_developer_console/commit/ad76b29
[1.1.0]: https://github.com/Lost-Rabbit-Digital/lrd_developer_console/commit/7b6510a
