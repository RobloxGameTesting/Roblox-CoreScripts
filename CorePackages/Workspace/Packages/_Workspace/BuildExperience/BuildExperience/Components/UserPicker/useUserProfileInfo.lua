local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local UserProfile = require(parent.DataHydration.UserProfile)

local function useUserProfileInfo(p: number)
	local fetchUserInfo = React.useMemo(function()
		return UserProfile.getAndFetchUserInfo(p)
	end, { p })

	local signalState = SignalsReact.useSignalState(fetchUserInfo.info)
	local signalState2 = SignalsReact.useSignalState(fetchUserInfo.status)

	return {
		displayName = if signalState ~= nil then signalState.displayName else "",
		username = if signalState ~= nil then signalState.username else "",
		hasVerifiedBadge = signalState ~= nil and signalState.hasVerifiedBadge,
		isLoading = signalState2 ~= "Ready",
	}
end

return useUserProfileInfo