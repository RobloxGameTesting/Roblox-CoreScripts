local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local EnteredChatFromEntryPoint = require(AppChat.Actions.EnteredChatFromEntryPoint)
local setAppChatVisible = require(AppChat.App.AppChatVisible).setAppChatVisible
local ParentContainerContext = require(AppChat.Contexts.ParentContainer.ParentContainerContext)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

return function()
	local parentContainer = React.useContext(ParentContainerContext)
	local visibilitySignal = parentContainer.visibilitySignal
	local getShouldSetAppChatVisible = parentContainer.getShouldSetAppChatVisible
	local entryPoint = parentContainer.entryPoint
	local dispatch = useDispatch()

	React.useEffect(function()
		local connection = visibilitySignal:connect(function(p, p2)
			if getShouldSetAppChatVisible(p) then
				setAppChatVisible(true)

				dispatch(EnteredChatFromEntryPoint(p2 or entryPoint))
			else
				setAppChatVisible(false)
			end
		end)

		return function()
			if connection then
				connection:disconnect()
			end
		end
	end, { setAppChatVisible, dispatch, visibilitySignal, getShouldSetAppChatVisible, entryPoint })
end