local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local HttpService = game:GetService("HttpService")

local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local Promise = require(parent.Promise)
local AppPage = require(parent.RobloxAppEnums).AppPage

local Images = UIBlox.App.ImageSet.Images
local ButtonVariant = Foundation.Enums.ButtonVariant
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local refreshProfilePlatformActionInfo = require(ProfilePlatform.Networking.refreshProfilePlatformActionInfo)
local refreshProfilePlatform = require(ProfilePlatform.Networking.refreshProfilePlatform)
local SeededPymk = require(ProfilePlatform.Networking.SeededPymk)
local Constants = require(ProfilePlatform.Common.Constants)
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums.ProfileTypes
local friendsStoreChallengeNetwork = require(ProfilePlatform.Networking.friendsStoreChallengeNetwork)
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk
local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

local USER_FRIENDING_ERRORS = Constants.USER_FRIENDING_ERRORS
local STATUS_CODES = Constants.STATUS_CODES

local function loadSeededPymkRow(data)
	local profileSessionId = data.profileWrapperContext.profileSessionId
	if data.buttonSurface ~= Enums.ButtonSurface.Actions or profileSessionId == nil then
		return
	end

	Promise.try(SeededPymk.fetchSeededPymkPage, profileSessionId, data.profileId, AppPage.ProfilePlatform)
		:catch(function() end)
end

local function setErrorToast(data, p: string, value)
	local function getErrorToastMessage(statusCode, code)
		if p == Enums.ProfileActions.AddFriend or p == Enums.ProfileActions.AddFriendFromContacts then
			if statusCode == STATUS_CODES.BAD_REQUEST then
				return ({
					[USER_FRIENDING_ERRORS.INVALID_TARGET_USER_ERROR] = data.localized.invalidTargetUserError,
					[USER_FRIENDING_ERRORS.ALREADY_FRIEND_ERROR] = data.localized.alreadyFriendError,
					[USER_FRIENDING_ERRORS.MAX_FRIENDS_ERROR] = data.localized.maxFriendsError,
					[USER_FRIENDING_ERRORS.INVALID_NICKNAME_ERROR] = data.localized.invalidNicknameError,
				})[code]
			elseif statusCode == STATUS_CODES.UNAUTHORIZED then
				return ({
					[USER_FRIENDING_ERRORS.UNAUTHORIZED_ERROR] = data.localized.unauthorizedError,
				})[code]
			elseif statusCode == STATUS_CODES.FORBIDDEN then
				return ({
					[USER_FRIENDING_ERRORS.USER_BANNED_ERROR] = data.localized.userBannedError,
					[USER_FRIENDING_ERRORS.USER_BLOCKED_ERROR] = data.localized.userBlockedError,
					[USER_FRIENDING_ERRORS.USER_NOT_PASSED_CAPTCHA_ERROR] = data.localized.userNotPassedCaptchaError,
				})[code]
			elseif statusCode == STATUS_CODES.TOO_MANY_REQUESTS then
				return ({
					[USER_FRIENDING_ERRORS.TOO_MANY_REQUESTS_ERROR] = data.localized.tooManyRequestsError,
				})[code]
			end
		end
		return nil
	end

	if value ~= nil then
		local statusCode = value.StatusCode
		local decoded = if value.Body then HttpService:JSONDecode(value.Body) else nil

		local code
		if decoded and decoded.errors and decoded.errors[1] and decoded.errors[1].code then
			code = decoded.errors[1].code
		end

		local errorToastMessage = getErrorToastMessage(statusCode, code) or data.localized.defaultFriendingError
		data.dispatch(setCurrentToastMessage({
			toastMessage = errorToastMessage,
			isLocalized = true,
		}))
	else
		data.dispatch(setCurrentToastMessage({
			toastMessage = data.localized.defaultFriendingError,
			isLocalized = true,
		}))
	end
end

return {
	[Enums.ProfileActions.AddFriend] = function(data)
		return {
			text = data.localized[Enums.ProfileActions.AddFriend],
			variant = ButtonVariant.Emphasis,
			onActivated = {
				[ProfileTypes.User] = function()
					data.analytics.fireAnalyticsEvent(EventNames.CTAButtonAddFriend, {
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

					data.dispatch(setCurrentToastMessage({
						toastMessage = data.localized.friendRequestSentToast,
						toastIcon = Images["icons/actions/friends/friendAdd"],
						isLocalized = true,
					}))
					local friendship = friendsStore.RequestFriendship(
						data.profileId,
						data.profileWrapperContext.sourceInfo.friendshipOriginSourceType,
						nil,
						friendsStoreChallengeNetwork
					)

					return friendship:andThen(function()
						if FFlagProfilePlatformSeededPymk then
							loadSeededPymkRow(data)
						end
						return data.dispatch(
							refreshProfilePlatformActionInfo(data.profileId, data.actionsComponentRequest)
						)
					end)
						:catch(function(err)
							setErrorToast(data, Enums.ProfileActions.AddFriend, err)
						end)
				end,
			},
		}
	end,

	[Enums.ProfileActions.AddFriendFromContacts] = function(data)
		return {
			variant = ButtonVariant.Emphasis,
			text = data.localized[Enums.ProfileActions.AddFriendFromContacts],
			onActivated = {
				[ProfileTypes.Contact] = function()
					data.dispatch(setCurrentToastMessage({
						toastMessage = data.localized.friendRequestSentToast,
						toastIcon = Images["icons/actions/friends/friendAdd"],
						isLocalized = true,
					}))
					local friendship = friendsStore.RequestFriendship(
						data.profileId,
						nil,
						{ isContact = true },
						friendsStoreChallengeNetwork
					)

					return friendship:andThen(function()
						return data.dispatch(refreshProfilePlatform({
							profileType = data.profileType,
							profileId = data.profileId,
							components = {
								Enums.Components.ContactProfileHeader,
								Enums.Components.Actions,
								Enums.Components.ContactDescription,
							},
						}))
					end)
						:catch(function(err)
							setErrorToast(data, Enums.ProfileActions.AddFriendFromContacts, err)
						end)
				end,
			},
		}
	end,

	[Enums.ProfileActions.AddFriendFromContactsSent] = function(p)
		return {
			variant = ButtonVariant.Subtle,
			text = p.localized[Enums.ProfileActions.AddFriendFromContactsSent],
			onActivated = {
				[ProfileTypes.Contact] = function() end,
			},
			isDisabled = true,
		}
	end,

	[Enums.ProfileActions.CannotAddFriend] = function(p)
		return {
			text = p.localized[Enums.ProfileActions.CannotAddFriend],
			onActivated = {
				[ProfileTypes.User] = function() end,
			},
			isDisabled = true,
		}
	end,
}