local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local createIsRobloxSubscriberGetter = require(script.Parent.createIsRobloxSubscriberGetter)

local function useIsRobloxSubscriber(p: string?)
	local isRobloxSubscriberGetter = React.useMemo(function()
		return createIsRobloxSubscriberGetter(p)
	end, { p })

	local signalState = useSignalState(isRobloxSubscriberGetter)
	return signalState
end

return useIsRobloxSubscriber