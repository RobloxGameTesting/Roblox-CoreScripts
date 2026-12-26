local Package = script.Parent.Parent
local React = require(Package.React)
local RoactNavigation = require(Package.RoactNavigation)
local Context = RoactNavigation.Context
local SignalsReact = require(Package.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local createSignalsNavigationObject = require(script.Parent.createSignalsNavigationObject)

local function SignalsNavigationContainer(props)
	local signalState = useSignalState(props.navigation.getNavigation)

	React.useEffect(function()
		props.navigation.notifyEvents()
	end)

	return React.createElement(Context.Provider, { value = signalState }, props.children)
end

return SignalsNavigationContainer