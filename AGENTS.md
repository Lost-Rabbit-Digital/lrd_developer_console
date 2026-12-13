# AGENTS.md: lrd_developer_console (Rabbit Developer Console)

Guide for coding agents (Claude Code reads it through `CLAUDE.md`). The user-facing docs are [`README.md`](README.md).

## What this repo is

**Rabbit Developer Console**, a free Godot addon (MIT): an in-game terminal opened with <kbd>~</kbd>, with built-in
commands and an API for games to register their own. It runs inside players' games as the `Console` autoload.

| Path | What it is |
| --- | --- |
| `addons/rabbit_developer_console/rabbit_console.gd` | The `Console` autoload: UI built in code, parser, dispatch, autocomplete, history, release lock, input shield, `add_command` API |
| `addons/rabbit_developer_console/builtin_commands.gd` | Every built-in command (`register_all()`), the `help` overview text and the per-command help pages (`_build_help_pages()`) |
| `addons/rabbit_developer_console/rabbit_console_plugin.gd` | `EditorPlugin`: registers the `console/*` project settings and the `Console` autoload |
| `addons/rabbit_developer_console/plugin.cfg` | Name, version, `min_godot_version="4.3"` |
| `addons/rabbit_developer_console/GENERATE_DEBUG_COMMANDS.md` | User-facing LLM prompt that writes a game's `debug_console_commands.gd` |
| `addons/rabbit_developer_console/SKILL.md` | The agent guide that ships with the addon: how a game registers commands, aliases and watches and checks them headless. Linked from the README |
| `addons/rabbit_developer_console/demo_scenes/` | 2D/3D demo scenes (the dev project's main scene) |
| `tests/unit/test_*.gd` | gdUnit4 suites |
| `addons/gdUnit4`, `addons/lrd_profiler_debugger` | Vendored, dev-only (pinned in `lrd_addons.cfg`); never edit them here, never ship them |

## Commands

```bash
godot --headless --path . --import    # once after cloning, and after adding scripts
godot --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests/unit --ignoreHeadlessMode -c
```

The test run must end `Overall Summary: N test cases | 0 errors | 0 failures`. CI (`.github/workflows/ci.yml`) runs the
same two commands but is manual-only; test locally.

## Adding commands

- **Game commands** belong in the game, not here: `Console.add_command(...)`. See `GENERATE_DEBUG_COMMANDS.md` and the README's API section.
- **Built-in commands**: register in `builtin_commands.gd` `register_all()`, add a line to the `help` overview in the right
  category, a page in `_build_help_pages()` (or an `aliases` entry in `_show_command_help`), the README table, and a test.

## Rules and pitfalls

1. **Godot 4.3 compatibility in `addons/rabbit_developer_console/`**: no typed dictionaries, `@abstract` or other 4.4+ syntax/APIs. The dev project, tests and CI use 4.7.
2. **No `class_name` in the addon**; it installs into other people's projects. Optional integrations (lrd_run_log's `LRDUserPaths`, the `LRDProfilerDebugger` autoload) are found at runtime by name.
3. **No promotional links in anything that runs in players' games** (console UI, help text, `builtin_commands.gd`). Cross-promotion goes in the README only.
4. **Release builds are locked by default**: no input, no history file read or written. Keep `_is_release_build()` as the test seam.
5. **Untrusted text**: print it with `print_plain()` / `escape_bbcode()`; only `http(s)://` links are ever opened.
6. **Project settings**: register new `console/*` settings in `rabbit_console_plugin.gd` with `_register_setting()` (default must match the reader's fallback). Don't make registration save `project.godot`; only adding the autoload does.
7. **ZIPs ship only the addon folder** (`.gitattributes` export-ignore). Anything users need must live in `addons/rabbit_developer_console/`.
8. **`SKILL.md` is part of the product.** When you change `add_command`, `run_command`, argument handling or a public API method, update its examples in the same change and run them (a `-s` probe that registers a command and calls `run_command()` is enough); a stale example misleads every project that installed the addon.

## Releasing

Bump `version` in `addons/rabbit_developer_console/plugin.cfg`, add a `CHANGELOG.md` entry, and keep the README's
"Requires Godot" line in step with `min_godot_version`. The Asset Library listing is updated by hand.
