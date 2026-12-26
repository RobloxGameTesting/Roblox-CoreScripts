local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local createIsRobloxSubscriberGetter = require(script.Parent.createIsRobloxSubscriberGetter)

local function useIsRobloxSubscriberBinding(p: string?)
	local isRobloxSubscriberGetter = React.useMemo(function()
		return createIsRobloxSubscriberGetter(p)
	end, { p })

	return SignalsReact.useSignalBinding(isRobloxSubscriberGetter)
end

return useIsRobloxSubscriberBinding