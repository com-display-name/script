local argument = require("@self/argument")
local color = require("@self/argument/color")
local command = require("@self/command")
local duration = require("@self/argument/duration")
local guard = require("@self/guard")
local log = require("@self/log")
local parse = require("@self/parse")
local player = require("@self/argument/player")
local primitives = require("@self/argument/primitives")
local resolve = require("@self/resolve")
local result = require("@self/result")
local team = require("@self/argument/team")
local types = require("@self/types")
local user = require("@self/argument/user")
local vector = require("@self/argument/vector")
local services = require("@self/services")

if services.RunService and services.RunService:IsRunning() and services.RunService:IsServer() then
	error("Centurion (client-only build) cannot be used on the server. Require it from a LocalScript instead.")
end

export type Argument<O = any> = types.Argument<O>
export type ArgumentType<T = unknown> = types.ArgumentType<T>
export type ArgumentFn<T, O = any> = types.ArgumentFn<T, O>
export type Suggestion = types.Suggestion
export type SuggestionData = types.SuggestionData
export type SuggestionList = types.SuggestionList
export type SuggestionContext = types.SuggestionContext
export type Command<T...> = types.Command<T...>
export type CommandDefinition<T...> = types.CommandDefinition<T...>
export type CommandBuilder<T...> = types.CommandBuilder<T...>

export type Ok<T = unknown> = types.Ok<T>
export type Err = types.Err
export type Result<T = unknown> = types.Result<T>
export type Context = types.ExecutionContext
export type Response = types.Response
export type FailReason = types.FailReason
export type PlayerOptions = player.PlayerOptions
export type PlayersOptions = player.PlayersOptions
export type UserInfo = user.UserInfo

export type ArgumentRange = argument.ArgumentRange

export type LogLevel = log.LogLevel
export type LogInfo = log.LogInfo
export type Logger = log.Logger

export type Token = parse.Token
export type ParseResult = parse.ParseResult
export type Resolution = resolve.Resolution

return {
	register_command = command.register,
	command = command.command,
	register_guard = guard.register,
	unregister_guard = guard.unregister,
	add_global_guard = guard.add_global,
	register_type = argument.register_type,
	register_list_type = argument.register_list_type,
	set_skid_filter = player.set_skid_filter,
	unregister_command = command.unregister,

	create_enum = argument.enum,
	optional = argument.optional,
	num_args = argument.num_args,
	rest = argument.rest,
	transform_args = argument.transform,
	check_args = argument.check,
	transform_arg = argument.transform_value,
	check_arg = argument.check_value,
	assign_args = argument.assign,

	execute_command = command.execute,
	execute_text = function(text: string): types.ExecutionContext
		return command.execute_text(services.Players.LocalPlayer, text)
	end,
	set_logger = log.set_logger,

	parse_text = parse,
	resolve_command = function(text: string): resolve.Resolution
		return resolve(command.commands, text, command.by_lower)
	end,

	result = {
		ok = result.success,
		err = result.error,
	},

	registry = {
		commands = command.commands,
		types = argument.types,
		guards = guard.guards,
		global_guards = guard.global_guards,
	},
	args = {
		string = primitives.string,
		boolean = primitives.boolean,
		number = primitives.number,
		integer = primitives.integer,
		player = player.player,
		players = player.players,
		fuzzy_player = player.fuzzy_player,
		fuzzy_players = player.fuzzy_players,
		user = user,
		brick_color = color.brick_color,
		hex_color = color.hex_color,
		rgb_color = color.rgb_color,
		team = team,
		duration = duration,
		vector2 = vector.vector2,
		vector3 = vector.vector3,
	},
	events = {
		on_command_register = command.on_register,
		on_command_unregister = command.on_unregister,
		on_command_execute = command.on_execute,
		on_command_fail = command.on_fail,
	},
}
