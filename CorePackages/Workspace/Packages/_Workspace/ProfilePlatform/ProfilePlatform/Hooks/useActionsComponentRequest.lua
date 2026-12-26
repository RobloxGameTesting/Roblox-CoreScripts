local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local SocialCommon = require(parent.SocialCommon)

local Component = require(ProfilePlatform.Types.Component)
local buildUserActionsComponent = require(ProfilePlatform.Hooks.buildUserActionsComponent)
local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useAreWebViewsSupported = require(ProfilePlatform.Hooks.useAreWebViewsSupported)
local useIsProfileQrCodeEnabled = require(ProfilePlatform.Hooks.useIsProfileQrCodeEnabled)
local useCanRenderTransferOnProfile = require(ProfilePlatform.Hooks.useCanRenderTransferOnProfile)
local useCanSeeChatTab = require(ProfilePlatform.Hooks.useCanSeeChatTab)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local FFlagProfilePlatformEnableCurrencyTransfer = require(parent.SharedFlags).FFlagProfilePlatformEnableCurrencyTransfer

return function()
	local profileWrapperContext = useProfileWrapperContext()

	local deepValue = getDeepValue(profileWrapperContext, "sourceInfo.contextualInfoType")
	local areWebViewsSupported = useAreWebViewsSupported()
	local isProfileQrCodeEnabled = useIsProfileQrCodeEnabled()
	local canRenderTransferOnProfile = useCanRenderTransferOnProfile()
	local canSeeChatTab = useCanSeeChatTab()
	local localUserId = useLocalUserId()
	local isSelfView = tostring(profileWrapperContext.profileId) == tostring(localUserId)

	return React.useMemo(function()
		return buildUserActionsComponent(deepValue, {
			areWebViewsSupported = areWebViewsSupported,
			isProfileQrCodeEnabled = isProfileQrCodeEnabled,
			canRenderTransferInProfile =
				if FFlagProfilePlatformEnableCurrencyTransfer then canRenderTransferOnProfile else false,

			canSeeChatTab = canSeeChatTab,
			isSelfView = isSelfView,
		})
	end, {
		deepValue,
		areWebViewsSupported,
		isProfileQrCodeEnabled,
		if FFlagProfilePlatformEnableCurrencyTransfer then canRenderTransferOnProfile else nil,
		canSeeChatTab,
		isSelfView,
	})
end