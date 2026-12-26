local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Foundation = require(parent.Foundation)
local FFlagSocialFollowAttribution = require(parent.SharedFlags).FFlagSocialFollowAttribution

local FollowAttribution = if FFlagSocialFollowAttribution then require(parent.SocialCommon.FollowAttribution) else nil

local ButtonVariant = Foundation.Enums.ButtonVariant

local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local GroupsNetworking = require(ProfilePlatform.Networking.GroupsNetworking)
local notifyCommunityMembershipChanged = require(ProfilePlatform.Utils.notifyCommunityMembershipChanged)
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui
local getProfilePlatform = require(ProfilePlatform.Networking.getProfilePlatform)
local refreshProfilePlatformActionInfo = require(ProfilePlatform.Networking.refreshProfilePlatformActionInfo)
local getAvailableCommunityComponents = require(ProfilePlatform.Hooks.getAvailableCommunityComponents)
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums.ProfileTypes

local FFlagProfilePlatformEnableUserFollow = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableUserFollow)
local Following = require(parent.DataHydration.Following)
local FollowingStore = Following.FollowingStore
local FollowingUpdateErrorTypeEnum = Following.FollowingUpdateErrorTypeEnum
local createChallengeNetwork = require(parent.GenericChallenges).Middleware.createChallengeNetwork

local function handleUpdateUserFollowStatus(data, callback, toastMessage: string, callback2)
	return callback(data.profileId, createChallengeNetwork()):andThen(function()
		if FFlagSocialFollowAttribution and callback2 then
			callback2()
		end
		data.dispatch(setCurrentToastMessage({
			toastMessage = toastMessage,
			isLocalized = true,
		}))
		return data.dispatch(refreshProfilePlatformActionInfo(data.profileId, data.actionsComponentRequest))
	end, function(err)
		data.dispatch(setCurrentToastMessage({
			toastMessage = if err ~= nil and err.errorType == FollowingUpdateErrorTypeEnum.Captcha
				then data.localized.userNotPassedCaptchaError
				else data.localized.somethingIsWrongToast,
			isLocalized = true,
		}))
	end)
end

return {
	[Enums.ProfileActions.Follow] = function(data)
		return {
			variant = ButtonVariant.Standard,
			text = data.localized[Enums.ProfileActions.Follow],
			onActivated = {
				[ProfileTypes.User] = if FFlagProfilePlatformEnableUserFollow
					then function()
						data.analytics.fireAnalyticsEvent(EventNames.CTAButtonFollow, {
							buttonSurface = data.buttonSurface,
						})
						return handleUpdateUserFollowStatus(
							data,
							FollowingStore.get().Follow,
							data.localized.followedToast,
							if FFlagSocialFollowAttribution then function()
								FollowAttribution.reportFollowSuccess({
									surface = FollowAttribution.Surface.Profile,
									source = data.profileWrapperContext.sourceInfo.source,
								})
							end else nil
						)
					end
					else nil,

				[ProfileTypes.Community] = function()
					data.analytics.fireAnalyticsEvent(EventNames.CTAButtonFollow, {
						buttonSurface = data.buttonSurface,
					})

					return data.dispatch(GroupsNetworking.JoinGroup.API({ groupId = data.profileId }))
						:andThen(function()
							data.dispatch(getProfilePlatform.API({
								profileType = data.profileType,
								profileId = data.profileId,
								components = getAvailableCommunityComponents(),
								includeComponentOrdering = true,
							}))
							if FFlagEnableGroupSidebarSdui then
								notifyCommunityMembershipChanged()
							end
						end)
				end,
			},
		}
	end,

	[Enums.ProfileActions.Unfollow] = function(data)
		if data.profileType == ProfileTypes.Community and data.viewerOwnsOpenCommunity then
			return nil
		end

		return {
			text = data.localized[Enums.ProfileActions.Unfollow],
			onActivated = {
				[ProfileTypes.User] = if FFlagProfilePlatformEnableUserFollow
					then function()
						data.analytics.fireAnalyticsEvent(EventNames.ContextualMenuButtonUnfollow, {
							buttonSurface = data.buttonSurface,
						})
						return handleUpdateUserFollowStatus(
							data,
							FollowingStore.get().Unfollow,
							data.localized.unfollowedToast
						)
					end
					else nil,

				[ProfileTypes.Community] = function()
					data.analytics.fireAnalyticsEvent(EventNames.ContextualMenuButtonUnfollow, {
						buttonSurface = data.buttonSurface,
					})

					return data.dispatch(GroupsNetworking.LeaveGroup.API({
						groupId = data.profileId,
						userId = data.localUserId,
					}))
						:andThen(function()
							data.dispatch(getProfilePlatform.API({
								profileType = data.profileType,
								profileId = data.profileId,
								components = getAvailableCommunityComponents(),
								includeComponentOrdering = true,
							}))
							if FFlagEnableGroupSidebarSdui then
								notifyCommunityMembershipChanged()
							end
						end)
				end,
			},
		}
	end,
}