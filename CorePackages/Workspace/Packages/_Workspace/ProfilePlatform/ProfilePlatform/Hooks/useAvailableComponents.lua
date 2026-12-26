local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local SocialCommon = require(parent.SocialCommon)

local Component = require(ProfilePlatform.Types.Component)
local Enums = require(ProfilePlatform.Common.Enums)
local getAvailableUserComponents = require(ProfilePlatform.Hooks.getAvailableUserComponents)
local getAvailableCommunityComponents = require(ProfilePlatform.Hooks.getAvailableCommunityComponents)
local getAvailableContactComponents = require(ProfilePlatform.Hooks.getAvailableContactComponents)
local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useAreWebViewsSupported = require(ProfilePlatform.Hooks.useAreWebViewsSupported)
local useIsProfileQrCodeEnabled = require(ProfilePlatform.Hooks.useIsProfileQrCodeEnabled)
local useCanRenderTransferOnProfile = require(ProfilePlatform.Hooks.useCanRenderTransferOnProfile)
local useCanSeeChatTab = require(ProfilePlatform.Hooks.useCanSeeChatTab)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local FFlagProfilePlatformEnableVR = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableVR)

local FFlagProfilePlatformEnableCurrencyTransfer = require(parent.SharedFlags).FFlagProfilePlatformEnableCurrencyTransfer
local FFlagLuaProfileWebParity = require(parent.SharedFlags).FFlagLuaProfileWebParity
local FFlagAddIEMProfilePage = require(parent.SharedFlags).FFlagAddIEMProfilePage

return function()
	local profileWrapperContext = useProfileWrapperContext()
	local profileType = profileWrapperContext.profileType

	local deepValue = getDeepValue(profileWrapperContext, "sourceInfo.contextualInfoType")
	local areWebViewsSupported = useAreWebViewsSupported()
	local isProfileQrCodeEnabled = useIsProfileQrCodeEnabled()
	local canRenderTransferOnProfile = useCanRenderTransferOnProfile()
	local canSeeChatTab = useCanSeeChatTab()
	local localUserId = useLocalUserId()
	local isSelfView = tostring(profileWrapperContext.profileId) == tostring(localUserId)

	local isInExperienceProfile = FFlagLuaProfileWebParity
		and FFlagAddIEMProfilePage
		and getDeepValue(profileWrapperContext, "sourceInfo.source") == Enums.Sources.InExperienceProfile

	local useMemo = React.useMemo
	local function fn()
		if profileType == Enums.ProfileTypes.User then
			local v

			if FFlagProfilePlatformEnableVR then
				v = {
					areWebViewsSupported = areWebViewsSupported,
					isProfileQrCodeEnabled = isProfileQrCodeEnabled,
					canRenderTransferInProfile =
						if FFlagProfilePlatformEnableCurrencyTransfer then canRenderTransferOnProfile else false,

					canSeeChatTab = canSeeChatTab,
					isSelfView = isSelfView,
					isInExperienceProfile = if FFlagLuaProfileWebParity then isInExperienceProfile else nil,
				}
			else
				v = {
					canRenderTransferInProfile =
						if FFlagProfilePlatformEnableCurrencyTransfer then canRenderTransferOnProfile else false,

					canSeeChatTab = canSeeChatTab,
					isSelfView = isSelfView,
					isInExperienceProfile = if FFlagLuaProfileWebParity then isInExperienceProfile else nil,
				}
			end

			return getAvailableUserComponents(deepValue, v)
		end

		if profileType == Enums.ProfileTypes.Community then
			return getAvailableCommunityComponents()
		end

		if profileType == Enums.ProfileTypes.Contact then
			return getAvailableContactComponents()
		end

		return {}
	end
	local v

	if FFlagProfilePlatformEnableVR then
		v = {
			profileType,
			deepValue,
			isSelfView,
			if FFlagProfilePlatformEnableCurrencyTransfer then canRenderTransferOnProfile else nil,
			canSeeChatTab,
			if FFlagLuaProfileWebParity then isInExperienceProfile else nil,
		}
	else
		v = {
			profileType,
			deepValue,
			areWebViewsSupported,
			isProfileQrCodeEnabled,
			isSelfView,
			if FFlagProfilePlatformEnableCurrencyTransfer then canRenderTransferOnProfile else nil,
			canSeeChatTab,
			if FFlagLuaProfileWebParity then isInExperienceProfile else nil,
		}
	end

	local result = useMemo(fn, v)

	return result
end