local SocialCommon = script:FindFirstAncestor("SocialCommon")
local RecommendationContextType = require(SocialCommon.Enums.RecommendationContextType)
local ContextualInfoTypes = require(SocialCommon.Enums.ContextualInfoTypes)
local parent = SocialCommon.Parent
local FFlagShowClassmatesOnPYMK = require(parent.SharedFlags.FFlagShowClassmatesOnPYMK)

local function getRecommendationContextualInfoType(p)
	local contextType = p.contextType
	local rawValue = contextType and contextType.rawValue()

	if rawValue == RecommendationContextType.MutualFriends.rawValue() then
		return ContextualInfoTypes.MutualFriends
	end
	if rawValue == RecommendationContextType.Frequents.rawValue() then
		return ContextualInfoTypes.Frequents
	end
	if rawValue == RecommendationContextType.Contacts.rawValue() then
		return ContextualInfoTypes.Contacts
	end
	if FFlagShowClassmatesOnPYMK and rawValue == RecommendationContextType.Classmates.rawValue() then
		return ContextualInfoTypes.Classmates
	end
	return nil
end

return getRecommendationContextualInfoType