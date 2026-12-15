local fakes = require("./fakes")

local centurion = require("../../src/centurion")
local command_module = require("../../src/centurion/command")
local testkit = require("./testkit").test()

local TEST, CASE, CHECK = testkit.TEST, testkit.CASE, testkit.CHECK

local alice = fakes.add_player("Alice")
local bob = fakes.add_player("Bob")
fakes.add_team("Red")

centurion.register_command("echo", {
	arguments = function()
		return centurion.args.string("text")
	end,
	callback = function(_ctx, text: string)
		return text
	end,
})

centurion.register_command("kick", {
	arguments = function()
		return centurion.args.player("target")
	end,
	callback = function(_ctx, target: Player)
		return `kicked {target.Name}`
	end,
})

centurion.register_command("mute", {
	callback = function()
		return "muted"
	end,
})

centurion.register_command("join", {
	arguments = function()
		return centurion.args.team("team")
	end,
	callback = function(_ctx, team: Team)
		return `joined {team.Name}`
	end,
})

local function message(ctx: centurion.Context): string?
	return ctx.response and ctx.response.message
end

TEST("execute", function()
	local ctx = centurion.execute_command(alice, "echo", { "hi" })

	CASE("runs a command with no restrictions")
	CHECK(ctx.response and ctx.response.success and message(ctx) == "hi")

	CASE("resolves player arguments through Players")
	CHECK(message(centurion.execute_command(alice, "kick", { "bob" })) == "kicked Bob")

	CASE("resolves team arguments through Teams")
	CHECK(message(centurion.execute_command(alice, "join", { "Red" })) == "joined Red")
	CHECK(
		message(centurion.execute_command(alice, "join", { "Blue" }))
			== "Invalid value for 'team': Team 'Blue' not found."
	)
end)

TEST("command builder", function()
	CASE("registers the command once a callback is given")
	local builder = centurion.command({ "greet", "hello" }, {
		arguments = function()
			return centurion.args.string("name"), centurion.optional(centurion.args.integer("times"))
		end,
	})
	CHECK(centurion.registry.commands.greet == nil)

	builder:callback(function(_ctx, name, times)
		return string.rep(`hi {name} `, times or 1):sub(1, -2)
	end)
	CHECK(centurion.registry.commands.greet ~= nil)
	CHECK(centurion.registry.commands.hello == centurion.registry.commands.greet)

	CASE("passes the definition through")
	CHECK(centurion.registry.commands.greet.arguments ~= nil)

	CASE("executes with transformed arguments")
	CHECK(message(centurion.execute_command(alice, "greet", { "Bob", "2" })) == "hi Bob hi Bob")
	CHECK(message(centurion.execute_command(alice, "hello", { "Bob" })) == "hi Bob")

	CASE("works without arguments")
	centurion.command("ping", {}):callback(function()
		return "pong"
	end)
	CHECK(message(centurion.execute_command(alice, "ping", {})) == "pong")
end)











TEST("global guards", function()
	CASE("block every command until removed")
	local remove = centurion.add_global_guard(function(ctx)
		ctx.error("blocked")
		return false
	end)
	CHECK(message(centurion.execute_command(alice, "echo", { "hi" })) == "blocked")
	remove()
	CHECK(message(centurion.execute_command(alice, "echo", { "hi" })) == "hi")

	CASE("removing twice is a no-op")
	local remove_other = centurion.add_global_guard(function()
		return true
	end)
	remove()
	CHECK(#centurion.registry.global_guards == 1)
	remove_other()
	remove_other()
	CHECK(#centurion.registry.global_guards == 0)

	CASE("a guard removing itself doesn't skip the next one")
	local remove_self
	remove_self = centurion.add_global_guard(function()
		remove_self()
		return true
	end)
	local remove_blocker = centurion.add_global_guard(function(ctx)
		ctx.error("blocked")
		return false
	end)
	CHECK(message(centurion.execute_command(alice, "echo", { "hi" })) == "blocked")
	remove_blocker()
	CHECK(#centurion.registry.global_guards == 0)
end)

TEST("named guards", function()
	CASE("registering a command with an unknown guard errors")
	CHECK(not pcall(centurion.register_command, "guarded", {
		guards = { "missing" },
		callback = function() end,
	}))
	CHECK(centurion.registry.commands.guarded == nil)

	CASE("can be unregistered and registered again")
	centurion.register_guard("deny", function()
		return false
	end)
	centurion.unregister_guard("deny")
	CHECK(centurion.registry.guards.deny == nil)
	centurion.register_guard("deny", function()
		return false
	end)
	CHECK(centurion.registry.guards.deny ~= nil)
	centurion.unregister_guard("deny")

	CASE("unregistering an unknown guard errors")
	CHECK(not pcall(centurion.unregister_guard, "deny"))
end)

TEST("guard responses", function()
	local remove

	CASE("a guard's own error is kept")
	remove = centurion.add_global_guard(function(ctx)
		ctx.error("blocked")
		return false
	end)
	CHECK(message(centurion.execute_command(alice, "echo", { "hi" })) == "blocked")
	remove()

	CASE("a guard's own reply is kept")
	remove = centurion.add_global_guard(function(ctx)
		ctx.reply("not now")
		return false
	end)
	local ctx = centurion.execute_command(alice, "echo", { "hi" })
	CHECK(message(ctx) == "not now")
	CHECK(ctx.response.success)
	remove()

	CASE("denying without a response gives a default error")
	remove = centurion.add_global_guard(function()
		return false
	end)
	ctx = centurion.execute_command(alice, "echo", { "hi" })
	CHECK(message(ctx) == "You cannot execute this command.")
	CHECK(not ctx.response.success)
	remove()

	CASE("a named guard gets the default error too")
	centurion.register_guard("deny", function()
		return false
	end)
	centurion.register_command("denied", {
		guards = { "deny" },
		callback = function()
			return "ran"
		end,
	})
	CHECK(message(centurion.execute_command(alice, "denied")) == "You cannot execute this command.")
	centurion.unregister_command("denied")
	centurion.unregister_guard("deny")
end)

TEST("argument types", function()
	CASE("registering a duplicate type errors")
	CHECK(not pcall(centurion.register_type, "string", {
		transform = function(text)
			return centurion.result.ok(text)
		end,
	}))
end)

TEST("number types", function()
	centurion.register_command("num", {
		arguments = function()
			return centurion.args.number("n")
		end,
		callback = function(_ctx, n: number)
			return tostring(n)
		end,
	})
	centurion.register_command("int", {
		arguments = function()
			return centurion.args.integer("n")
		end,
		callback = function(_ctx, n: number)
			return tostring(n)
		end,
	})
	centurion.register_command("vec", {
		arguments = function()
			return centurion.args.vector3("v")
		end,
		callback = function()
			return "ok"
		end,
	})
	centurion.register_command("rgb", {
		arguments = function()
			return centurion.args.rgb_color("c")
		end,
		callback = function()
			return "ok"
		end,
	})

	local function ok(cmd: string, arg: string): boolean
		local res = centurion.execute_command(alice, cmd, { arg }).response
		return res ~= nil and res.success
	end

	CASE("finite numbers are accepted")
	CHECK(ok("num", "1.5") and ok("num", "-3") and ok("num", "1e5"))
	CHECK(ok("int", "42") and ok("int", "1e3"))

	CASE("infinity and NaN identifiers are accepted for numbers only")
	for _, text in { "inf", "-inf", "infinity", "-infinity", "+inf", "+infinity", "nan", "INF", "NaN" } do
		CHECK(ok("num", text))
		CHECK(not ok("int", text))
	end
	CHECK(not ok("num", "1e999"))
	CHECK(not ok("num", "-1e999"))

	CASE("vector components must be finite")
	CHECK(ok("vec", "1,2,3"))
	CHECK(not ok("vec", "1,inf,3"))
	CHECK(not ok("vec", "nan,0,0"))

	-- Color3 doesn't exist outside roblox, so only the rejection is checked
	CASE("NaN doesn't slip past the RGB range check")
	CHECK(
		message(centurion.execute_command(alice, "rgb", { "nan,0,0" }))
			== "Invalid value for 'c': All RGB components must be valid numbers."
	)

	for _, name in { "num", "int", "vec", "rgb" } do
		centurion.unregister_command(name)
	end
end)

TEST("empty arguments", function()
	centurion.register_command("flag", {
		arguments = function()
			return centurion.args.boolean("b")
		end,
		callback = function()
			return "ran"
		end,
	})

	-- only reachable by sending args directly, since parsing never yields
	-- an empty unquoted token. transforms used to receive nil and throw
	CASE("empty and blank arguments are passed as an empty string")
	for _, text in { "", "   " } do
		local ok, ctx = pcall(centurion.execute_command, alice, "flag", { text })
		CHECK(ok)
		CHECK(ok and message(ctx) == "Invalid value for 'b': '' is not a boolean")
	end

	CASE("a quoted empty string gives the same result")
	CHECK(message(centurion.execute_command(alice, "flag", { '""' })) == "Invalid value for 'b': '' is not a boolean")

	centurion.register_command("find", {
		arguments = function()
			return centurion.args.player("target")
		end,
		callback = function()
			return "ran"
		end,
	})

	CASE("blank player arguments are reported as not found")
	CHECK(
		message(centurion.execute_command(alice, "find", { "" })) == "Invalid value for 'target': Player '' not found."
	)

	centurion.unregister_command("flag")
	centurion.unregister_command("find")
end)

TEST("register events", function()
	local registered: { string } = {}
	local unregistered: { string } = {}
	local stop_register = centurion.events.on_command_register(function(name)
		table.insert(registered, name)
	end)
	local stop_unregister = centurion.events.on_command_unregister(function(name)
		table.insert(unregistered, name)
	end)

	centurion.register_command({ "teleport", "tp" }, {
		callback = function() end,
	})

	CASE("register fires once per alias")
	CHECK(table.concat(registered, ",") == "teleport,tp")

	centurion.unregister_command("tp")

	CASE("unregister fires for every name removed")
	table.sort(unregistered)
	CHECK(table.concat(unregistered, ",") == "teleport,tp")

	CASE("all aliases are removed")
	CHECK(centurion.registry.commands["teleport"] == nil)

	stop_register()
	stop_unregister()
end)

TEST("fail events", function()
	local failures: { string } = {}
	local executed: { string } = {}
	local stop_fail = centurion.events.on_command_fail(function(ctx, reason)
		table.insert(failures, `{ctx.command}:{reason}`)
	end)
	local stop_execute = centurion.events.on_command_execute(function(ctx)
		table.insert(executed, ctx.command)
	end)

	local remove_guard = centurion.add_global_guard(function(ctx)
		return ctx.command ~= "guarded_echo"
	end)
	centurion.register_command("guarded_echo", {
		callback = function() end,
	})
	centurion.register_command("broken", {
		callback = function()
			error("boom")
		end,
	})

	local function run(executor: Player, name: string, args: { string }?): string
		table.clear(failures)
		table.clear(executed)
		centurion.execute_command(executor, name, args)
		return table.concat(failures, ",")
	end

	-- keep the callback's error out of the test output
	centurion.set_logger(function() end)

	CASE("each step a command can stop at is reported")
	CHECK(run(bob, "no_such_command") == "no_such_command:unknown")
	CHECK(run(alice, "guarded_echo") == "guarded_echo:guard")
	CHECK(run(alice, "join", { "Blue" }) == "join:arguments")
	CHECK(run(alice, "broken") == "broken:callback")

	CASE("a failed command doesn't fire on_command_execute")
	CHECK(#executed == 0)

	CASE("a successful command fires on_command_execute only")
	CHECK(run(alice, "echo", { "hi" }) == "" and executed[1] == "echo")

	CASE("a broken listener doesn't stop the response")
	local stop_broken = centurion.events.on_command_fail(function()
		error("listener")
	end)
	local ctx = centurion.execute_command(alice, "no_such_command")
	CHECK(message(ctx) == "Unknown command")
	stop_broken()

	CASE("disconnecting stops the events")
	stop_fail()
	CHECK(run(alice, "no_such_command") == "")

	centurion.set_logger(nil)
	stop_execute()
	remove_guard()
	centurion.unregister_command("guarded_echo")
	centurion.unregister_command("broken")
end)



TEST("replaced commands are rechecked before the callback", function()
	local ran = false
	centurion.register_command("recheck_replace", {
		guards = {
			function()
				centurion.unregister_command("recheck_replace")
				centurion.register_command("recheck_replace", {
					callback = function()
						return "new"
					end,
				})
				return true
			end,
		},
		callback = function()
			ran = true
			return "old"
		end,
	})
	local replaced = centurion.execute_command(bob, "recheck_replace", {})
	CHECK(not ran)
	CHECK(message(replaced) == "Unknown command")
	centurion.unregister_command("recheck_replace")
end)

TEST("callback-less commands", function()
	centurion.register_command("remote", {})

	CASE("executing one fails with an explanation")
	local ctx = centurion.execute_command(alice, "remote", { "a" })
	CHECK(ctx.response ~= nil and ctx.response.success == false)
	CHECK(ctx.response ~= nil and string.find(ctx.response.message, "has no callback", 1, true) ~= nil)

	centurion.unregister_command("remote")
end)

TEST("execute_text", function()
	centurion.register_command("shout_text", {
		arguments = function()
			return centurion.args.string("text")
		end,
		callback = function(_ctx, text: string)
			return text
		end,
	})

	CASE("resolves and executes raw input as the given executor")
	local ctx = command_module.execute_text(bob, "Shout_Text hello")
	CHECK(ctx.response ~= nil and ctx.response.success == true and ctx.response.message == "hello")

	CASE("unknown input fails as an unknown command")
	local unknown = command_module.execute_text(bob, "no_such_command_xyz")
	CHECK(unknown.response ~= nil and unknown.response.success == false)

	centurion.unregister_command("shout_text")
end)

TEST("command names ignore case", function()
	centurion.register_command("Shout", {
		arguments = function()
			return centurion.args.string("text")
		end,
		callback = function(_ctx, text: string)
			return text
		end,
	})

	CASE("input resolves to the registered name")
	CHECK(centurion.resolve_command("shout hi").name == "Shout")
	CHECK(centurion.resolve_command("SHOUT hi").name == "Shout")

	CASE("a name differing only in case can't be registered")
	CHECK(not pcall(centurion.register_command, "shout", { callback = function() end }))
	CHECK(not pcall(centurion.register_command, { "whisper", "Whisper" }, { callback = function() end }))
	CHECK(centurion.registry.commands["shout"] == nil)
	CHECK(centurion.registry.commands["whisper"] == nil)

	centurion.unregister_command("Shout")

	CASE("unregistering frees the name in any case")
	CHECK(centurion.resolve_command("shout hi").name == nil)
	CHECK(pcall(centurion.register_command, "shout", { callback = function() end }))

	centurion.unregister_command("shout")
end)

return nil
