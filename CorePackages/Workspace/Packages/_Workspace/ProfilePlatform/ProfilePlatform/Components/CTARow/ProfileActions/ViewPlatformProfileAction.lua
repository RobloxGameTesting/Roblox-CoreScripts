local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local FFlagEnablePlatformProfileContextualMenuOption = require(parent.SharedFlags).FFlagEnablePlatformProfileContextualMenuOption

local getPlatformFriendsService = require(ProfilePlatform.Utils.getPlatformFriendsService)
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums.ProfileTypes

return {
	[Enums.ProfileActions.ViewPlatformProfile] = if FFlagEnablePlatformProfileContextualMenuOption
		then function(data)
			local profilePlatformId = data.profileWrapperContext.profilePlatformId
			if not profilePlatformId or profilePlatformId == "" then
				return nil
			end

			return {
				text = data.localized[Enums.ProfileActions.ViewPlatformProfile],
				onActivated = {
					[ProfileTypes.User] = function()
						data.analytics.fireAnalyticsEvent(EventNames.ContextualMenuButtonViewPlatformProfile, {
							buttonSurface = data.buttonSurface,
						})
						getPlatformFriendsService:ShowProfile(data.profileWrapperContext.profilePlatformId)
					end,
				},
			}
		end
		else nil,
}