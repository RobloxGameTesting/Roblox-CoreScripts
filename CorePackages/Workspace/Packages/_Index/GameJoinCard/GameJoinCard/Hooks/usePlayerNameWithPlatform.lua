local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfiles = require(parent.UserProfiles)
local SharedFlags = require(parent.SharedFlags)

local FFlagSocialCarouselUseProfileStore = SharedFlags.FFlagSocialCarouselUseProfileStore
local FFlagUserProfilePlatformProfile = SharedFlags.FFlagUserProfilePlatformProfile

local function usePlayerNameWithPlatform(p: string)
	local combinedName, platformName, platformProfileId

	if FFlagSocialCarouselUseProfileStore then
		local namesByUserIds = React.useMemo(function()
			return UserProfiles.Stores.UserProfileStore.get().fetchNamesByUserIds(
				{ p },
				nil,
				FFlagUserProfilePlatformProfile
			)
		end, { p })

		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local result = namesByUserIds(p)
				local v = result and result.data and result.data[1]
				return if v and v.names then v.names.getCombinedName(p) else nil
			end)
		end, { namesByUserIds })

		local computed2 = React.useMemo(function()
			return Signals.createComputed(function(p)
				local result = namesByUserIds(p)
				local v = result and result.data and result.data[1]
				return if v and v.names then v.names.getPlatformName(p) else nil
			end)
		end, { namesByUserIds })

		local computed3 = React.useMemo(function()
			return Signals.createComputed(function(p)
				local result = namesByUserIds(p)
				local v = result and result.data and result.data[1]
				return if v then v.getPlatformProfileId(p) else nil
			end)
		end, { namesByUserIds })

		combinedName = SignalsReact.useSignalState(computed)
		platformName = SignalsReact.useSignalState(computed2)
		platformProfileId = SignalsReact.useSignalState(computed3)
	else
		local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = { p },
			query = UserProfiles.Queries.userProfilesDisplayUserPlatformNamesByUserIds,
		})

		combinedName = React.useMemo(function()
			if not userProfilesFetch.data then
				return nil
			end
			return UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, p)
		end, { userProfilesFetch.data, p })

		platformName = React.useMemo(function()
			if not userProfilesFetch.data then
				return nil
			end
			return UserProfiles.Selectors.getPlatformNameFromId(userProfilesFetch.data, p)
		end, { userProfilesFetch.data, p })

		platformProfileId = React.useMemo(function()
			if not userProfilesFetch.data then
				return nil
			end
			return UserProfiles.Selectors.getPlatformProfileIdFromId(userProfilesFetch.data, p)
		end, { userProfilesFetch.data, p })
	end

	if platformProfileId == "" then
		platformProfileId = nil
	end

	return {
		combinedName = combinedName,
		platformName = platformName,
		platformProfileId = platformProfileId,
	}
end

return usePlayerNameWithPlatform