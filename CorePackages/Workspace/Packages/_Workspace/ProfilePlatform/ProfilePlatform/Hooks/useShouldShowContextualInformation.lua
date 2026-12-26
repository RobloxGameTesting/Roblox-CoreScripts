local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)

local FFlagProfilePlatformAddCurrentlyPlaying = require(ProfilePlatform.Flags.FFlagProfilePlatformAddCurrentlyPlaying)
local FFlagRemoveMutualFriendsContextualInfo = require(ProfilePlatform.Flags.FFlagRemoveMutualFriendsContextualInfo)

return function(p: string?): boolean
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.UserProfileHeader) or {}
	local contextualInformation = profileJsonComponent.contextualInformation
	local context = contextualInformation and contextualInformation.context

	if not context or context == "None" then
		return false
	end

	if
		context == Enums.ContextualTypes.Presence
		and (p == Enums.PresenceTypes.Online or p == Enums.PresenceTypes.Offline)
	then
		return false
	end
	if
		FFlagProfilePlatformAddCurrentlyPlaying
		and p == Enums.PresenceTypes.InGame
		and context == Enums.ContextualTypes.Presence
	then
		return false
	end
	if FFlagRemoveMutualFriendsContextualInfo and context == Enums.ContextualTypes.MutualFriends then
		return false
	end

	return true
end