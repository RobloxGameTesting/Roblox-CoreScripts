local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Foundation = require(parent.Foundation)

local ButtonVariant = Foundation.Enums.ButtonVariant

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Contexts = SocialLuaAnalytics.Analytics.Enums.Contexts

local ProfileShareLinks = require(parent.ProfileShareLinks)
local ProfileSharePolicyEnum = ProfileShareLinks.Enums.ProfileSharePolicyEnum

local TextKeys = require(ProfilePlatform.Common.TextKeys)
local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums.ProfileTypes

return {
	[Enums.ProfileActions.ShareProfile] = function(data)
		return {
			variant = ButtonVariant.Standard,
			text = data.localized[Enums.ProfileActions.ShareProfile],
			onActivated = {
				[ProfileTypes.User] = function()
					data.analytics.fireAnalyticsEvent(EventNames.CTAButtonShareProfile, {
						buttonSurface = data.buttonSurface,
					})
					if data.profileShareLink.policy == ProfileSharePolicyEnum.Disabled then
						default:setClipboardText({
							context = Contexts.ProfileCard,
							text = string.format("%s/%s", data.PROFILE_SHARE_LINK_URL, data.profileId),
						})
						data.dispatch(setCurrentToastMessage({ toastMessage = TextKeys.LinkCopied }))
					else
						data.profileShareLink.onActivated()
					end
				end,
			},
		}
	end,
}