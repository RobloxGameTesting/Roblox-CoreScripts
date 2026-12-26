local LocalizationService = game:GetService("LocalizationService")

local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local useEventConnection = require(parent.ReactUtils).useEventConnection

local function useRobloxLocale()
	local state, setState = React.useState(LocalizationService.RobloxLocaleId)

	useEventConnection(LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"), function()
		setState(LocalizationService.RobloxLocaleId)
	end, {})

	return state
end

return useRobloxLocale