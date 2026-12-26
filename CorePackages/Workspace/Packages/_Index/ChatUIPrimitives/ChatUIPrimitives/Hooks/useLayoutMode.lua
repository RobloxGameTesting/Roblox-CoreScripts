local UserInputService = game:GetService("UserInputService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local useEventConnection = ReactUtils.useEventConnection

local function resolveLayoutMode(data): string -- 2 equivalent calls inferred from this helper
	if data.PreferredInput == Enum.PreferredInput.Gamepad then
		return "FlyOut"
	end
	if data.TouchEnabled and not data.MouseEnabled then
		return "Tray"
	end
	return "FlyOut"
end

local function useLayoutMode(mode)
	local instance = mode or UserInputService
	local state, setState = React.useState(function()
		return resolveLayoutMode(instance) -- inferred equivalent call
	end)

	local callback = React.useCallback(function()
		setState(resolveLayoutMode(instance)) -- inferred equivalent call
	end, { instance })
	useEventConnection(instance:GetPropertyChangedSignal("PreferredInput"), callback)

	return state
end

return useLayoutMode