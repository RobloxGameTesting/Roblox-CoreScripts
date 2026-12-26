local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local Cryo = require(parent.Cryo)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local PlayabilityStatusEnum = DiscoveryTypes.PlayabilityStatusEnum

local FFlagLuaAppUsePrevalidatedVideoGamePlayability = require(parent.SharedFlags).FFlagLuaAppUsePrevalidatedVideoGamePlayability

local list = {
	PlayabilityStatusEnum.UnderReview,
	PlayabilityStatusEnum.UniverseRootPlaceIsPrivate,
	PlayabilityStatusEnum.InsufficientPermissionFriendsOnly,
	PlayabilityStatusEnum.InsufficientPermissionGroupOnly,
	PlayabilityStatusEnum.GameUnapproved,
	PlayabilityStatusEnum.AccountRestricted,
	PlayabilityStatusEnum.ComplianceBlocked,
	PlayabilityStatusEnum.ContextualPlayabilityRegionalCompliance,
	PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls,
	PlayabilityStatusEnum.ContextualPlayabilityAgeGated,
	PlayabilityStatusEnum.ContextualPlayabilityUnrated,
	PlayabilityStatusEnum.ContextualPlayabilityAgeGatedByDescriptor,
	PlayabilityStatusEnum.ContextualPlayabilityExperienceBlockedParentalControls,
	PlayabilityStatusEnum.ContextualPlayabilityRequireParentApproval,
	PlayabilityStatusEnum.ContextualPlayabilityAgeCheckRequired,
	PlayabilityStatusEnum.ContextualPlayabilityCoreGated,
	PlayabilityStatusEnum.ContextualPlayabilityUnverifiedSeventeenPlusUser,
}

local function isVideoEligibleForPlayability(flag: boolean, p, flag2: boolean?): boolean
	if FFlagLuaAppUsePrevalidatedVideoGamePlayability and flag2 then
		return true
	end

	if flag and p ~= nil then
		if p.isPlayable == true then
			return true
		elseif Cryo.List.find(list, p.playabilityStatus) ~= nil then
			return false
		end

		return true
	end

	return false
end

return isVideoEligibleForPlayability