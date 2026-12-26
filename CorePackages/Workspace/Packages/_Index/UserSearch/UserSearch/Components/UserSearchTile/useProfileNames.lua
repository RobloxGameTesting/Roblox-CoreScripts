local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local UserProfiles = require(parent.UserProfiles)

local function useProfileNames(p)
	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { p.userId },
		query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
	})

	local username
	if userProfilesFetch.data then
		username = UserProfiles.Selectors.getUsernameFromId(userProfilesFetch.data, p.userId)
	end

	local username2 = if username then UserProfiles.Formatters.formatUsername(username) else nil

	local combinedName
	if userProfilesFetch.data then
		combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, p.userId)
	end

	return {
		username = username2,
		combinedName = combinedName,
	}
end

return useProfileNames