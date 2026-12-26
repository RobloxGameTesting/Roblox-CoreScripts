local ExpChatIntegration = script:FindFirstAncestor("ExpChatIntegration")
local parent = ExpChatIntegration.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local ChatPlatformContext = require(script.Parent.ChatPlatformContext)
local useChatPlatform = require(script.Parent.useChatPlatform)

local function useInterpolatedClientSettings(p)
	local getInterpolators = useChatPlatform().getInterpolators
	local signalState = SignalsReact.useSignalState(getInterpolators)
	local getBackgroundColor = signalState.getBackgroundColor
	local getBackgroundTransparency = signalState.getBackgroundTransparency

	local state, setState = React.useState({
		BackgroundColor3 = getBackgroundColor(p),
		BackgroundTransparency = getBackgroundTransparency(p),
	})

	React.useEffect(function()
		setState({
			BackgroundColor3 = getBackgroundColor(p),
			BackgroundTransparency = getBackgroundTransparency(p),
		})
	end, { p, getBackgroundColor, getBackgroundTransparency })

	return state
end

return useInterpolatedClientSettings