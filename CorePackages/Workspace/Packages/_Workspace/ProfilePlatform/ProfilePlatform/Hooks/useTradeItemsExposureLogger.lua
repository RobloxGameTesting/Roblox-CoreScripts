local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useHasPaidTradingAccess = require(ProfilePlatform.Hooks.useHasPaidTradingAccess)
local logTradeItemsExposureIfEligible = require(ProfilePlatform.Utils.logTradeItemsExposureIfEligible)

local function useTradeItemsExposureLogger()
	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext.profileId
	local isUser = profileWrapperContext.profileType == Enums.ProfileTypes.User
	local localUserId = useLocalUserId()
	local localUserId2 = tostring(localUserId)
	local localHasPaidTradingAccess = useHasPaidTradingAccess(localUserId2)
	local otherHasPaidTradingAccess = useHasPaidTradingAccess(if isUser then profileId else nil)

	return React.useCallback(function()
		if not isUser then
			return
		end

		logTradeItemsExposureIfEligible({
			profileId = tostring(profileId),
			localUserId = localUserId2,
			localHasPaidTradingAccess = localHasPaidTradingAccess,
			otherHasPaidTradingAccess = otherHasPaidTradingAccess,
		})
	end, { profileId, localUserId2, localHasPaidTradingAccess, otherHasPaidTradingAccess, isUser })
end

return useTradeItemsExposureLogger