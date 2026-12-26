local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local AppChatVisible = require(AppChat.App.AppChatVisible)
local RoactUtils = require(parent.RoactUtils)

local useExternalEvent = RoactUtils.Hooks.useExternalEvent
local useState = React.useState
local useCallback = React.useCallback

local function useIsAppChatVisible(flag: boolean?)
	local state, setState = useState(flag or false)

	useExternalEvent(AppChatVisible.BindableEvent.Event, function(flag: boolean)
		if flag ~= state then
			setState(flag)
		end
	end, { state })

	local callback = useCallback(function()
		setState(false)
	end, { setState })

	return state, callback
end

return useIsAppChatVisible