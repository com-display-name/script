local Players = game:GetService("Players")

local app = require("@self/app")
local px = require("@self/px")
local state = require("@self/state")
local theme = require("@self/theme")
local types = require("@self/types")
local vide = require("./vide")

local Mounted = false
local Dispose: (() -> ())?

local function Mount(keys: { Enum.KeyCode }?)
	if mounted then
		return
	end
	mounted = true

	if keys then
		state.activation_keys(keys)
	end

	local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local containers: { Instance } = { PlayerGui }
	if typeof(gethui) == "function" then
		local Ok, Hui = pcall(gethui)
		if Ok and Hui then
			table.insert(containers, 1, Hui :: Instance)
		end
	end
	local CoreOk, CoreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if CoreOk and CoreGui then
		table.insert(containers, if containers[1] == PlayerGui then 1 else 2, CoreGui :: Instance)
	end

	for _, container in containers do
		local existing = container:FindFirstChild("Centurion")
		if existing then
			existing:Destroy()
		end
	end

	local MountedOk = false
	for _, container in containers do
		local Ok = pcall(function()
			Dispose = vide.mount(function()
				px.mount()
				return vide.create "ScreenGui" {
					Name = "Centurion",
					ResetOnSpawn = false,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					DisplayOrder = state.display_order,

					app(),
				}
			end, container)
		end)
		if Ok then
			MountedOk = true
			break
		end
	end

	if not MountedOk then
		mounted = false
		error("Centurion: failed to mount the UI in any container (gethui/CoreGui/PlayerGui).")
	end
end

local function Unmount()
	if Dispose then
		Dispose()
		Dispose = nil
	end
	mounted = false
	state.opened(false)
	state.focused(false)
end

local function SetOpt<T>(source: () -> T, value: T?)
	if value == nil then
		return
	end
	source(value)
end

local function Configure(options: types.OptionsPartial)
	SetOpt(state.hide_on_lost_focus, options.hide_on_lost_focus)
	SetOpt(state.activation_keys, options.activation_keys)
	SetOpt(state.theme, options.theme)
	SetOpt(state.font, options.font)
	SetOpt(state.transparency, options.transparency)

	SetOpt(state.text_size, options.text_size)
	SetOpt(state.subtext_size, options.subtext_size)

	SetOpt(state.anchor, options.anchor)
	SetOpt(state.position, options.position)
	SetOpt(state.width, options.width)
	SetOpt(state.display_order, options.display_order)

	SetOpt(state.visible_suggestions, options.visible_suggestions)
	SetOpt(state.max_suggestions, options.max_suggestions)
	SetOpt(state.format_date, options.format_date)

	SetOpt(state.header_title, options.header_title)
	SetOpt(state.header_icon, options.header_icon)
	SetOpt(state.clear_button, options.clear_button)
end

local function Clear()
	state.logs({})
end

local function Notify(Message: string, Success: boolean?, Command: string?)
	local logs = table.clone(state.logs())
	table.insert(logs, {
		command = Command or "Chat command",
		response = {
			success = Success == true,
			message = Message,
			timestamp = os.time(),
		},
	})
	state.logs(logs)
end

local function Open()
	state.opened(true)
	state.focused(true)
end

local function Close()
	state.opened(false)
	state.focused(false)
end

local function Toggle()
	if state.opened() then
		Close()
	else
		Open()
	end
end

local function IsOpen(): boolean
	return state.opened()
end

return {
	Mount = Mount,
	Unmount = Unmount,
	Configure = Configure,
	Clear = Clear,
	Notify = Notify,
	Open = Open,
	Close = Close,
	Toggle = Toggle,
	IsOpen = IsOpen,
	Themes = theme.themes,
}
