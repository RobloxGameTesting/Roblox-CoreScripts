local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfiles = require(parent.UserProfiles)
local SharedFlags = require(parent.SharedFlags)

local FFlagSocialCarouselUseProfileStore = SharedFlags.FFlagSocialCarouselUseProfileStore
local FFlagUserProfilePlatformProfile = SharedFlags.FFlagUserProfilePlatformProfile

local function usePlayerName(p: string)
	if FFlagSocialCarouselUseProfileStore then
		local namesByUserIds = React.useMemo(function()
			return UserProfiles.Stores.UserProfileStore.get().fetchNamesByUserIds({ p })
		end, { p })

		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local result = namesByUserIds(p)
				local v = result and result.data and result.data[1]
				return if v and v.names then v.names.getCombinedName(p) else nil
			end)
		end, { namesByUserIds })

		return SignalsReact.useSignalState(computed) or ""
	end

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { p },
		query = if FFlagUserProfilePlatformProfile
			then UserProfiles.Queries.userProfilesCombinedNameByUserIds
			else UserProfiles.Queries.userProfilesCombinedAndPlatformByUserIds,
	})

	return React.useMemo(function()
		if not userProfilesFetch.data then
			return ""
		end
		return UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, p) or ""
	end, { userProfilesFetch.data, p })
end

return usePlayerName