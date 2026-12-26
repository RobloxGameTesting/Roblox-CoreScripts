local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useCallback = React.useCallback
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount

local LearnMorePartialModalContainer = require(script.Parent.LearnMorePartialModalContainer)
local Logger = require(script.Parent.Logger)

local v = {}

local function LearnMorePartialModalScreen(p)
	local union = Cryo.Dictionary.union(v, p)
	local navigation = union.navigation
	assert(type(navigation) ~= "nil", "LearnMorePartialModalScreen should be wrapped with React Navigation")
	local param = navigation and navigation.getParam and navigation.getParam("conversationId", nil)

	useEffectOnMount(function()
		Logger:info("LearnMorePartialModalScreen mounted")
	end)

	local onDismissed = useCallback(function()
		navigation.goBack()
	end, { navigation })

	return React.createElement(LearnMorePartialModalContainer, {
		conversationId = param,
		onDismissed = onDismissed,
	})
end

return LearnMorePartialModalScreen