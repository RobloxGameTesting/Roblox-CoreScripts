local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local UserProfiles = require(parent.UserProfiles)

return function(p: string)
	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { p },
		query = UserProfiles.Queries.userProfilesDisplayNameAndUsernameByUserIds,
	})

	if not userProfilesFetch.data then
		return {
			displayName = "",
			username = "",
		}
	end

	return {
		displayName = UserProfiles.Selectors.getDisplayNameFromId(userProfilesFetch.data, p) or "",
		username = UserProfiles.Selectors.getUsernameFromId(userProfilesFetch.data, p) or "",
	}
end