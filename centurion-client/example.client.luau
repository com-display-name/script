local centurion = require(script.Parent.CenturionClient.centurion)
local centurion_ui = require(script.Parent.CenturionClient.CenturionUI)

local function describe(value: any): string
	if value == nil then
		return "<none>"
	end

	local kind = typeof(value)
	if kind == "Instance" then
		return `{value.ClassName}({value.Name})`
	elseif kind == "BrickColor" then
		return `BrickColor({value.Name})`
	elseif kind == "Color3" then
		return `Color3({math.floor(value.R * 255)}, {math.floor(value.G * 255)}, {math.floor(value.B * 255)})`
	elseif kind == "table" then
		if #value > 0 then
			local parts = {}
			for _, item in value do
				table.insert(parts, describe(item))
			end
			return "[" .. table.concat(parts, ", ") .. "]"
		end
		if typeof(value.Name) == "string" then
			return value.Name
		end
		return "table"
	else
		return tostring(value)
	end
end

centurion.register_guard("has_character", function(ctx)
	return ctx.executor.Character ~= nil
end)

local global_guard_on = true
centurion.add_global_guard(function(ctx)
	return global_guard_on or ctx.command == "toggleguard"
end)

local difficulty = centurion.register_type("difficulty", centurion.create_enum({ "easy", "normal", "hard", "impossible" }))

local shout_text = centurion.register_type("shout_text", {
	transform = function(text)
		return centurion.result.ok(text:upper() .. "!")
	end,
	check = function(text)
		if text == "" then
			return "say something first"
		end
		return nil
	end,
	suggestions = function()
		return { "hello", "wow" }
	end,
})

local word_list = centurion.register_list_type("word_list", {
	transform = function(texts)
		return centurion.result.ok(texts)
	end,
})

centurion.register_command("echo", {
	description = "Print a message back",
	arguments = function()
		return centurion.args.string("message", "The message to echo back")
	end,
	callback = function(ctx, message)
		return "Echo: " .. message
	end,
})

centurion.register_command("clearhistory", {
	description = "Clear the terminal history (there are no built-in commands, register your own)",
	callback = function()
		centurion_ui.Clear()
		return ""
	end,
})

centurion.register_command({ "hi", "hello", "hey" }, {
	description = "Greet with an aliased name",
	callback = function()
		return "hi!"
	end,
})

centurion.register_command("say hello", {
	description = "A command whose name has a space in it",
	callback = function()
		return "you said hello"
	end,
})

centurion.register_command("demo_string", {
	description = "arg type: string, with custom suggestions",
	arguments = function()
		return centurion.args.string("word", "A word", { "alpha", { text = "beta", description = "the second one" } })
	end,
	callback = function(ctx, word)
		return `string -> {describe(word)}`
	end,
})

centurion.register_command("demo_boolean", {
	description = "arg type: boolean (true/false/yes/no/y/n)",
	arguments = function()
		return centurion.args.boolean("flag", "true or false")
	end,
	callback = function(ctx, flag)
		return `boolean -> {describe(flag)}`
	end,
})

centurion.register_command("demo_number", {
	description = "arg type: number",
	arguments = function()
		return centurion.args.number("value", "Any number, try 3.5")
	end,
	callback = function(ctx, value)
		return `number -> {describe(value)}`
	end,
})

centurion.register_command("demo_integer", {
	description = "arg type: integer",
	arguments = function()
		return centurion.args.integer("value", "A whole number")
	end,
	callback = function(ctx, value)
		return `integer -> {describe(value)}`
	end,
})

centurion.register_command("demo_player", {
	description = "arg type: player (exact username, @me, @random disabled here)",
	arguments = function()
		return centurion.args.player("target", "Exact username", nil, { random = false })
	end,
	callback = function(ctx, target)
		return `player -> {describe(target)}`
	end,
})

centurion.register_command("demo_fuzzy_player", {
	description = "arg type: fuzzy_player (display name or name prefix also work)",
	arguments = function()
		return centurion.args.fuzzy_player("target", "Username, display name, or prefix")
	end,
	callback = function(ctx, target)
		return `fuzzy_player -> {describe(target)}`
	end,
})

centurion.register_command("demo_players", {
	description = "arg type: players (comma-separated, @all/@others disabled here)",
	arguments = function()
		return centurion.args.players("targets", "Usernames separated by commas, try Alice,Bob", nil, { all = false })
	end,
	callback = function(ctx, targets)
		return `players -> {describe(targets)}`
	end,
})

centurion.register_command("demo_fuzzy_players", {
	description = "arg type: fuzzy_players (comma-separated)",
	arguments = function()
		return centurion.args.fuzzy_players("targets", "Names, display names, or prefixes separated by commas")
	end,
	callback = function(ctx, targets)
		return `fuzzy_players -> {describe(targets)}`
	end,
})

centurion.register_command("demo_user", {
	description = "arg type: user (any username or #id, even offline)",
	arguments = function()
		return centurion.args.user("who", "Try @me, a username, or #1234")
	end,
	callback = function(ctx, who)
		return `user -> id={who.id} name={who.name} player={describe(who.player)}`
	end,
})

centurion.register_command("demo_team", {
	description = "arg type: team",
	arguments = function()
		return centurion.args.team("team", "Name of a Team in the Teams service")
	end,
	callback = function(ctx, team)
		return `team -> {describe(team)} color={describe(team.Color)}`
	end,
})

centurion.register_command("demo_brickcolor", {
	description = "arg type: brick_color",
	arguments = function()
		return centurion.args.brick_color("color", "A BrickColor name, try Toothpaste")
	end,
	callback = function(ctx, color)
		return `brick_color -> {describe(color)}`
	end,
})

centurion.register_command("demo_hexcolor", {
	description = "arg type: hex_color",
	arguments = function()
		return centurion.args.hex_color("color", "A hex color, try ff8800")
	end,
	callback = function(ctx, color)
		return `hex_color -> {describe(color)}`
	end,
})

centurion.register_command("demo_rgbcolor", {
	description = "arg type: rgb_color (one comma-separated token)",
	arguments = function()
		return centurion.args.rgb_color("color", "Try 255,128,0")
	end,
	callback = function(ctx, color)
		return `rgb_color -> {describe(color)}`
	end,
})

centurion.register_command("demo_duration", {
	description = "arg type: duration, returns seconds",
	arguments = function()
		return centurion.args.duration("length", "Try 30s, 2m, 1h30m, or 1d12h")
	end,
	callback = function(ctx, length)
		return `duration -> {length}s`
	end,
})

centurion.register_command("demo_vector2", {
	description = "arg type: vector2 (one comma-separated token)",
	arguments = function()
		return centurion.args.vector2("point", "Try 10,20")
	end,
	callback = function(ctx, point)
		return `vector2 -> {describe(point)}`
	end,
})

centurion.register_command("demo_vector3", {
	description = "arg type: vector3 (one comma-separated token)",
	arguments = function()
		return centurion.args.vector3("point", "Try 1,2,3")
	end,
	callback = function(ctx, point)
		return `vector3 -> {describe(point)}`
	end,
})

centurion.register_command("demo_optional", {
	description = "modifier: optional",
	arguments = function()
		return centurion.optional(centurion.args.string("maybe", "You may leave this out"))
	end,
	callback = function(ctx, maybe)
		return `optional -> {describe(maybe)}`
	end,
})

centurion.register_command("demo_rest", {
	description = "modifier: rest, takes everything left as a list",
	arguments = function()
		return centurion.rest(centurion.args.string("words", "As many words as you want"))
	end,
	callback = function(ctx, words)
		return `rest -> {table.concat(words, " ")}`
	end,
})

centurion.register_command("demo_numargs", {
	description = "modifier: num_args, exactly 3 integers",
	arguments = function()
		return centurion.num_args(centurion.args.integer("rolls"), 3)
	end,
	callback = function(ctx, rolls)
		local total = 0
		for _, roll in rolls do
			total += roll
		end
		return `num_args -> {describe(rolls)} (sum {total})`
	end,
})

centurion.register_command("demo_enum", {
	description = "create_enum: one of a fixed list",
	arguments = function()
		return difficulty("level", "easy, normal, hard, or impossible")
	end,
	callback = function(ctx, level)
		return `enum -> {describe(level)}`
	end,
})

centurion.register_command("demo_custom", {
	description = "custom type from register_type",
	arguments = function()
		return shout_text("text", "Gets uppercased with a !")
	end,
	callback = function(ctx, text)
		return `custom -> {describe(text)}`
	end,
})

centurion.register_command("demo_listtype", {
	description = "custom list type from register_list_type",
	arguments = function()
		return word_list("words", "One comma-separated token, try a,b,c")
	end,
	callback = function(ctx, words)
		return `list type -> {describe(words)}`
	end,
})

centurion.register_command("combo", {
	description = "several argument kinds in one command",
	arguments = function()
		return centurion.args.boolean("flag", "true or false"),
			centurion.args.number("amount", "A number"),
			centurion.optional(centurion.args.string("label", "Optional label")),
			centurion.optional(centurion.rest(centurion.args.string("notes", "The rest")))
	end,
	callback = function(ctx, flag, amount, label, notes)
		return `flag={describe(flag)} amount={describe(amount)} label={describe(label)} notes={table.concat(notes or {}, " ")}`
	end,
})

centurion.register_command("mega", {
	description = "every argument type in one command: required types, manual enum/custom types, optional, rest",
	arguments = function()
		return centurion.args.string("text", "any string, try hello"),
			centurion.args.boolean("flag", "true or false"),
			centurion.args.number("amount", "a number, try 3.5"),
			centurion.args.integer("count", "a whole number, try 42"),
			centurion.args.player("target", "an exact username"),
			centurion.args.players("targets", "comma-separated usernames, try Alice,Bob"),
			centurion.args.fuzzy_player("fuzzy_target", "a display name or name prefix"),
			centurion.args.fuzzy_players("fuzzy_targets", "comma-separated fuzzy names, try ali,bo"),
			centurion.args.user("who", "a username, #id, or @me"),
			centurion.args.brick_color("brick", "a BrickColor name, try Toothpaste"),
			centurion.args.hex_color("hex", "a hex color, try ff8800"),
			centurion.args.rgb_color("rgb", "try 255,128,0"),
			centurion.args.team("team", "a Team name"),
			centurion.args.duration("length", "try 1h30m"),
			centurion.args.vector2("point2", "try 10,20"),
			centurion.args.vector3("point3", "try 1,2,3"),
			difficulty("level", "manual enum type: easy, normal, hard, or impossible"),
			shout_text("shout", "manual custom type from register_type"),
			word_list("words", "manual custom list type, try a,b,c"),
			centurion.optional(centurion.args.string("label", "an optional label")),
			centurion.optional(centurion.rest(centurion.args.string("notes", "the rest, optional")))
	end,
	callback = function(ctx, text, flag, amount, count, target, targets, fuzzy_target, fuzzy_targets, who, brick, hex, rgb, team, length, point2, point3, level, shout, words, label, notes)
		return table.concat({
			`text={describe(text)}`,
			`flag={describe(flag)}`,
			`amount={describe(amount)}`,
			`count={describe(count)}`,
			`target={describe(target)}`,
			`targets={describe(targets)}`,
			`fuzzy_target={describe(fuzzy_target)}`,
			`fuzzy_targets={describe(fuzzy_targets)}`,
			`who={who.name}({who.id})`,
			`brick={describe(brick)}`,
			`hex={describe(hex)}`,
			`rgb={describe(rgb)}`,
			`team={describe(team)}`,
			`length={length}s`,
			`point2={describe(point2)}`,
			`point3={describe(point3)}`,
			`level={describe(level)}`,
			`shout={describe(shout)}`,
			`words={describe(words)}`,
			`label={describe(label)}`,
			`notes={table.concat(notes or {}, " ")}`,
		}, " | ")
	end,
})

centurion.command({ "built", "made" }, {
	description = "builder style, with an alias",
	arguments = function()
		return centurion.args.integer("times", "How many times")
	end,
}):callback(function(ctx, times)
	return string.rep("built! ", times)
end)

centurion.register_command("needschar", {
	description = "guarded by the named has_character guard",
	guards = { "has_character" },
	callback = function(ctx)
		return `your character is {describe(ctx.executor.Character)}`
	end,
})

centurion.register_command("say", {
	description = "guarded by an inline guard function",
	guards = {
		function(ctx)
			return ctx.arguments[1] ~= "blocked"
		end,
	},
	arguments = function()
		return centurion.args.string("text")
	end,
	callback = function(ctx, text)
		return `you said {text}`
	end,
})

centurion.register_command("toggleguard", {
	description = "turn the global guard on or off",
	arguments = function()
		return centurion.args.boolean("enabled")
	end,
	callback = function(ctx, enabled)
		global_guard_on = enabled
		return `global guard {(enabled and "on" or "off")}`
	end,
})

centurion.register_command("speed", {
	description = "Set your WalkSpeed (client only)",
	guards = { "has_character" },
	arguments = function()
		return centurion.args.number("speed", "Walk speed to set")
	end,
	callback = function(ctx, speed)
		local humanoid = ctx.executor.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = speed
			return `WalkSpeed set to {speed}`
		end
		return "Character not found."
	end,
})

centurion.register_command("exec", {
	description = "run another command by name via execute_text",
	arguments = function()
		return centurion.rest(centurion.args.string("text"))
	end,
	callback = function(ctx, words)
		local executed = centurion.execute_text(table.concat(words, " "))
		if executed.response then
			return executed.response.message
		end
		return "no response"
	end,
})

centurion_ui.Mount()
centurion_ui.Configure({ clear_button = true })
