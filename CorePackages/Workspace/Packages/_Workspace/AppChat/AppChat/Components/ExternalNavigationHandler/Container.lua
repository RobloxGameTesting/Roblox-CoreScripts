local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useSignalState = require(parent.SignalsReact).useSignalState
local ExternalNavigationHandler = require(script.Parent.ExternalNavigationHandler)
local GetExternalNavigationRequestStore = require(AppChat.Stores.GetExternalNavigationRequestStore)

local memo = React.memo(function(p)
	local externalNavigationRequestStore = GetExternalNavigationRequestStore(false)
	local signalState = useSignalState(externalNavigationRequestStore.getRequest)

	return React.createElement(
		ExternalNavigationHandler,
		Cryo.Dictionary.join(p, signalState, {
			completeExternalNavigation = externalNavigationRequestStore.completeExternalNavigation,
		})
	)
end)

return memo