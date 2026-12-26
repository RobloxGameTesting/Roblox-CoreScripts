local GamePlayButton = script:FindFirstAncestor("GamePlayButton")

local parent = GamePlayButton.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local PlayabilityStatusEnum = DiscoveryTypes.PlayabilityStatusEnum

local FFlagLuaAppPlayButtonAmpAgeCheckFlow = require(parent.SharedFlags).FFlagLuaAppPlayButtonAmpAgeCheckFlow

local kind = {
	AgeVerification = "AgeVerification",
	UpdatePlaytestSettings = "UpdatePlaytestSettings",
	TrustedFriends = "TrustedFriends",
}

local function getType(p: string?)
	if
		p == PlayabilityStatusEnum.ContextualPlayabilityUnverifiedSeventeenPlusUser
		or FFlagLuaAppPlayButtonAmpAgeCheckFlow and p == PlayabilityStatusEnum.ContextualPlayabilityAgeCheckRequired
	then
		return kind.AgeVerification
	end

	if
		p == PlayabilityStatusEnum.ContextualPlayabilityPlaytestDisabled
		or p == PlayabilityStatusEnum.ContextualPlayabilityRequireParentApproval
	then
		return kind.UpdatePlaytestSettings
	elseif p == PlayabilityStatusEnum.ContextualPlayabilityTrustedFriendRequired then
		return kind.TrustedFriends
	end

	return nil
end

return {
	Type = kind,
	getType = getType,
}