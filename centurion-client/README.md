# centurion-client

A client-only build of [centurion](https://github.com/paradoxuum/centurion)
(a command framework for Roblox), with the terminal UI included.

Everything runs locally in a `LocalScript`:

- There is no server counterpart, no RemoteEvents, and no Zap networking.
  `src/centurion/network/`, `src/centurion/sync.luau`, and
  `src/centurion/limit.luau` from upstream were removed, along with the
  server-side command syncing they powered.
- Commands must be registered locally with a `callback`; callback-less
  commands fail with an explanatory error instead of being forwarded
  somewhere.
- No roles or permissions: every locally registered command is available
  in the terminal. There is no server syncing of commands or access.
- Requiring the core from a running server errors immediately.
- Upstream's networking APIs (`setup_networking`, `set_network_handler`,
  `set_execute_limits`) were removed entirely, along with the
  roles/permissions system.
- Added `centurion.execute_text("speed 32")`, which resolves raw input and
  executes it as the local player. `execute_command(executor, name, args,
  input)` is unchanged.
- No built-in commands: upstream's UI `clear` and `theme` commands (and
  `centurion_ui.register_commands()`) were removed. Register your own;
  `example.client.luau` shows a `clearhistory` command calling
  `centurion_ui.Clear()`.

## Layout

```text
centurion-client/
  default.project.json   Rojo project, maps everything below
  example.client.luau    standalone demo script (not synced by the Rojo
                         project and not included in main.lua)
  src/
    centurion/           core ModuleScript ("centurion")
    centurion-ui/        terminal UI ModuleScript ("CenturionUI")
    vide/                vendored Vide, used by the UI
  tests/unit/            adapted upstream unit tests (no sync/limit tests)
```

The Rojo project places the libraries under
`StarterPlayer > StarterPlayerScripts > CenturionClient`, so they are only
ever replicated to the client.

## Use

Build/sync with Rojo from this folder, then from any `LocalScript`:

```lua
local centurion = require(script.Parent.CenturionClient.centurion)
local centurion_ui = require(script.Parent.CenturionClient.CenturionUI)

centurion.register_command("hello", {
	description = "Say hello",
	callback = function()
		return "hi!"
	end,
})

centurion_ui.Mount()
```

Press F2 in game to open the terminal. The library registers no commands
of its own — autocomplete only ever suggests commands you register. For a
worked example of every argument type (string, boolean, number, integer,
player(s), fuzzy player(s), user, team, brick/hex/rgb color, duration,
vector2/3), the `optional`/`rest`/`num_args` modifiers, enums, custom
argument types, and guards, see `example.client.luau`: copy it into your
own `LocalScript` to try the demos. It is deliberately not synced by
`default.project.json` and not baked into `main.lua`.

## Single-file build

`main.lua` at the root of this folder is the whole library bundled into
one file with [darklua](https://github.com/seaofvoices/darklua) (luau
require mode), ready to `loadstring`:

```lua
local lib = loadstring(game:HttpGet("..."))() -- however you host it
lib.centurion.register_command("hello", {
	callback = function()
		return "hi!"
	end,
})
-- terminal is already mounted; press F2
```

Running it mounts the terminal (F2), registers no commands, and returns
`{ centurion = ..., CenturionUI = ... }`. When `getgenv` exists (executors),
the exports are also stored at `getgenv().__centurion_client`. Loading it
again replaces the previous terminal instead of stacking a second one.
It is generated from `src/`; regenerate it after changing the sources by
re-running darklua's process command with an entry point that requires
`./centurion` and `./centurion-ui` and mounts the UI.

## Tests

From this folder:

```text
luau tests/unit/tests.luau
```

The tests are upstream's suite minus the networking (`sync`) and remote
rate-limit (`limit`) tests, with the network-handler and
restricted-command-on-client cases rewritten for local execution.
