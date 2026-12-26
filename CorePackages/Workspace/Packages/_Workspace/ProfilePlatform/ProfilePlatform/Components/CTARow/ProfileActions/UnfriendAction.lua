local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local UIBlox = require(parent.UIBlox)

local Images = UIBlox.App.ImageSet.Images

local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local refreshProfilePlatformActionInfo = require(ProfilePlatform.Networking.refreshProfilePlatformActionInfo)
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums.ProfileTypes
local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

return {
	[Enums.ProfileActions.Unfriend] = function(data)
		return {
			text = data.localized[Enums.ProfileActions.Unfriend],
			onActivated = {
				[ProfileTypes.User] = function()
					data.analytics.fireAnalyticsEvent(EventNames.ContextualMenuButtonUnfriend, {
						buttonSurface = data.buttonSurface,
					})
					local unfriend = friendsStore.Unfriend(data.profileId)
					return unfriend:andThen(function()
						data.dispatch(setCurrentToastMessage({
							toastMessage = data.localized.friendRemovedToast,
							toastIcon = Images["icons/actions/friends/friendRemove"],
							isLocalized = true,
						}))
						return data.dispatch(
							refreshProfilePlatformActionInfo(data.profileId, data.actionsComponentRequest)
						)
					end)
				end,
			},
		}
	end,
}