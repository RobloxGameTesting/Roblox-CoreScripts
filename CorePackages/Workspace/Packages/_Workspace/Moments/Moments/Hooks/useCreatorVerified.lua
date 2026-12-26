local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfile = require(parent.DataHydration.UserProfile)

local useSignalState = SignalsReact.useSignalState

return function(p: number)
	local info = React.useMemo(function()
		return UserProfile.getAndFetchUserInfo(p).info
	end, { p })

	local signalState = useSignalState(info)

	return signalState ~= nil and signalState.hasVerifiedBadge
end