local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local ButtonVariant = Foundation.Enums.ButtonVariant
local Images = UIBlox.App.ImageSet.Images
local AppPage = RobloxAppEnums.AppPage

local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local myUserBlockingNetworking = require(ProfilePlatform.Networking.myUserBlockingNetworking)
local refreshProfilePlatformActionInfo = require(ProfilePlatform.Networking.refreshProfilePlatformActionInfo)
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local Constants = require(ProfilePlatform.Common.Constants)
local ProfileTypes = Enums.ProfileTypes

local FFlagProfileBlockingModalAboveSplitPane = require(ProfilePlatform.Flags.FFlagProfileBlockingModalAboveSplitPane)
local SplitPane = if FFlagProfileBlockingModalAboveSplitPane then require(parent.SplitPane) else nil

local USER_BLOCKING_ERRORS = Constants.USER_BLOCKING_ERRORS

local function isProfileAboveSplitPane() -- 1 equivalent call inferred from this helper
	local profileRoutePresentation = SplitPane.SplitPaneVariant.getProfileRoutePresentation(
		SplitPane.SplitPaneStore.getStore().getSupportPaneModeIfActive(false)
	)
	return profileRoutePresentation.rendersAboveSplitPane
end

return {
	[Enums.ProfileActions.Block] = function(data)
		return {
			text = data.localized[Enums.ProfileActions.Block],
			onActivated = {
				[ProfileTypes.User] = function()
					data.analytics.fireAnalyticsEvent(EventNames.ContextualMenuButtonBlock, {
						buttonSurface = data.buttonSurface,
					})
					data.navigation.push(AppPage.BlockingModal, {
						navProps = {
							userId = data.profileId,
							onBlockSuccess = function()
								data.dispatch(setCurrentToastMessage({
									toastMessage = data.localized.userBlockedToast,
									toastIcon = Images["icons/actions/block"],
									isLocalized = true,
								}))

								data.dispatch(
									refreshProfilePlatformActionInfo(data.profileId, data.actionsComponentRequest)
								)
							end,

							presentInOverlay =
								if FFlagProfileBlockingModalAboveSplitPane then isProfileAboveSplitPane() else nil, -- inferred equivalent call
						},
					})
				end,
			},
		}
	end,

	[Enums.ProfileActions.Unblock] = function(data)
		return {
			variant = ButtonVariant.Standard,
			text = data.localized[Enums.ProfileActions.Unblock],
			onActivated = {
				[ProfileTypes.User] = function()
					data.analytics.fireAnalyticsEvent(EventNames.CTAButtonUnblock, {
						buttonSurface = data.buttonSurface,
					})

					return data.dispatch(myUserBlockingNetworking.UnblockUserById.API({
						userId = data.profileId,
						currentUserId = data.localUserId,
					}))
						:andThen(function()
							return data.dispatch(
								refreshProfilePlatformActionInfo(data.profileId, data.actionsComponentRequest)
							)
						end)
						:catch(function(err)
							if
								err ~= nil
								and tonumber(err.Body) == USER_BLOCKING_ERRORS.PARENT_BLOCKED_TARGET_USER_ERROR
							then
								data.dispatch(setCurrentToastMessage({
									toastMessage = data.localized.unblockTargetParentManagedToast,
									isLocalized = true,
								}))
							elseif
								err ~= nil
								and tonumber(err.Body) == USER_BLOCKING_ERRORS.UNBLOCK_TARGET_NOT_BLOCKED_ERROR
							then
								data.dispatch(setCurrentToastMessage({
									toastMessage = data.localized.unblockTargetNotBlockedToast,
									isLocalized = true,
								}))
							elseif
								err ~= nil
								and tonumber(err.Body) == USER_BLOCKING_ERRORS.UNBLOCK_TARGET_BLOCKED_ON_PLATFORM
							then
								data.dispatch(setCurrentToastMessage({
									toastMessage = data.localized.blockedOnPlatformToast,
									isLocalized = true,
								}))
							else
								data.dispatch(setCurrentToastMessage({
									toastMessage = data.localized.somethingIsWrongToast,
									isLocalized = true,
								}))
							end
						end)
				end,
			},
		}
	end,
}