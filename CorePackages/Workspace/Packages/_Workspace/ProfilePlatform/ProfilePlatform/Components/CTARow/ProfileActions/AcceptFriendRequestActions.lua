local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)

local Images = UIBlox.App.ImageSet.Images
local ButtonVariant = Foundation.Enums.ButtonVariant

local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local NetworkingFriends = require(ProfilePlatform.Networking.NetworkingFriends)
local refreshProfilePlatformActionInfo = require(ProfilePlatform.Networking.refreshProfilePlatformActionInfo)
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums.ProfileTypes
local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

return {
	[Enums.ProfileActions.AcceptFriendRequest] = function(data)
		return {
			text = data.localized[Enums.ProfileActions.AcceptFriendRequest],
			variant = ButtonVariant.Emphasis,
			onActivated = {
				[ProfileTypes.User] = function()
					data.analytics.fireAnalyticsEvent(EventNames.CTAButtonAcceptFriendRequest, {
						buttonSurface = data.buttonSurface,
						absolutePosition = data.profileWrapperContext.sourceInfo.homepageCarouselAbsolutePosition,
						isHomePageCarousel = data.profileWrapperContext.sourceInfo.source == Enums.Sources.HomepageFriendsCarousel,
						isRecommendation = data.profileWrapperContext.sourceInfo.isRecommendation,
						source = data.profileWrapperContext.sourceInfo.source,
						contextualInfoType = data.profileWrapperContext.sourceInfo.contextualInfoType,
						recommendationContextType = data.profileWrapperContext.sourceInfo.recommendationContextType,
						recommendationRank = data.profileWrapperContext.sourceInfo.recommendationRank,
						recommendationSessionId = data.profileWrapperContext.sourceInfo.recommendationSessionId,
					})
					local acceptFriendRequest = friendsStore.AcceptFriendRequest(data.profileId)
					return acceptFriendRequest:andThen(function()
						data.dispatch(setCurrentToastMessage({
							toastMessage = data.localized.friendAcceptedToast,
							toastIcon = Images["icons/actions/friends/friendAdd"],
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

	[Enums.ProfileActions.AcceptOffNetworkFriendRequest] = function(data)
		return {
			text = data.localized[Enums.ProfileActions.AcceptOffNetworkFriendRequest],
			onActivated = {
				[ProfileTypes.User] = function()
					data.analytics.fireAnalyticsEvent(EventNames.CTAButtonAddFriendFromContacts, {
						shareLinkId = data.profileWrapperContext.sourceInfo.shareLinkId,
					})

					return data.dispatch(NetworkingFriends.AcceptFriendRequestWithToken.API({
						targetUserId = data.profileId,
						currentUserId = data.localUserId,
						friendingToken = data.profileWrapperContext.offNetworkFriendRequestToken,
					}))
						:andThen(function()
							data.dispatch(setCurrentToastMessage({
								toastMessage = data.localized.friendAcceptedToast,
								toastIcon = Images["icons/actions/friends/friendAdd"],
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