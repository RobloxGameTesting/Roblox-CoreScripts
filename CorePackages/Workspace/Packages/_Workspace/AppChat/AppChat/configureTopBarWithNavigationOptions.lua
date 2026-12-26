local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ArgCheck = require(parent.ArgCheck)
local Cryo = require(parent.Cryo)
local Roact = require(parent.Roact)
local RoactNavigation = require(parent.RoactNavigation)
local SignalsReact = require(parent.SignalsReact)

local createChatTopBar = require(AppChat.createChatTopBar)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)

local function TopBarFromStore(p)
	local navigation = p.navigation
	local activeChildNavigationOptions = RoactNavigation.getActiveChildNavigationOptions(navigation)
	local state = navigation.state
	local route = state.routes[state.index]

	local topBarStore = GetTopBarStore(false)
	local screenTopBar = topBarStore.getScreenTopBar(route.routeName)
	local signalState = SignalsReact.useSignalState(screenTopBar)
	ArgCheck.isType(signalState, "table", "screenTopBar")

	local currentSignalState = signalState
	local conversationId = route.params and route.params.conversationId
	local conversationId2 = signalState.conversationId
	if conversationId and conversationId2 and conversationId ~= conversationId2 then
		currentSignalState = Cryo.Dictionary.union(signalState, {
			headerText = {
				raw = "",
				shouldLocalize = false,
			},
		})
	end

	return createChatTopBar(Cryo.Dictionary.join(currentSignalState, activeChildNavigationOptions, {
		navigation = navigation,
	}))
end

return function(navigation)
	return Roact.createElement(TopBarFromStore, { navigation = navigation })
end