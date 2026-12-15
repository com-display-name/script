local argument = require("./.")
local finite = require("./finite")
local result = require("../result")
local types = require("../types")

local register = argument.register_type

local str = register("string", {
	transform = function(value: string): types.Result<string>
		return result.success(value)
	end,
})

local number = register("number", {
	transform = function(value: string): types.Result<number>
		local lowered = value:lower()
		if lowered == "inf" or lowered == "infinity" or lowered == "+inf" or lowered == "+infinity" then
			return result.success(math.huge)
		elseif lowered == "-inf" or lowered == "-infinity" then
			return result.success(-math.huge)
		elseif lowered == "nan" then
			return result.success(0 / 0)
		end

		local num = finite(value)
		if num == nil then
			return result.error(`'{value}' is not a number`)
		end
		return result.success(num)
	end,
	suggestions = function(_value: string, _executor: Player): { string }
		return { "inf", "-inf", "infinity", "-infinity", "nan" }
	end,
})

local int = register("integer", {
	transform = function(value: string): types.Result<number>
		local num = finite(value)
		if num == nil or math.floor(num) ~= num then
			return result.error(`'{value}' is not an integer`)
		end
		return result.success(num)
	end,
})

local bool_dict = {
	["true"] = true,
	["false"] = false,
	yes = true,
	ye = true,
	on = true,
	no = false,
	y = true,
	off = false,
	n = false,
}

local bool = register("boolean", {
	transform = function(value: string): types.Result<boolean>
		local bool_val = bool_dict[value:lower()]
		if bool_val == nil then
			return result.error(`'{value}' is not a boolean`)
		end
		return result.success(bool_val)
	end,
	suggestions = function(_value: string, _executor: Player): { string }
		return { "true", "false", "on", "off" }
	end,
})

return {
	string = str,
	number = number,
	integer = int,
	boolean = bool,
}
