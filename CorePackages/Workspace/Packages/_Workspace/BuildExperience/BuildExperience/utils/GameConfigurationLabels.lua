local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local ExperienceGuidelines = require(parent.DataHydration.ExperienceGuidelines)
local UniverseActivation = require(parent.DataHydration.UniverseActivation)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local PrivacyType = UniverseConfiguration.PrivacyType

local GAME_CONFIGURATION_AUDIENCE_PUBLIC = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PUBLIC
local GAME_CONFIGURATION_AUDIENCE_FRIENDS_ONLY = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_FRIENDS_ONLY
local GAME_CONFIGURATION_AUDIENCE_PRIVATE = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_PRIVATE
local GAME_CONFIGURATION_AUDIENCE_UNKNOWN = LocalizationStrings.GAME_CONFIGURATION_AUDIENCE_UNKNOWN

local audienceTextByPrivacyType = {
	[PrivacyType.Public] = GAME_CONFIGURATION_AUDIENCE_PUBLIC,
	[PrivacyType.FriendsOnly] = GAME_CONFIGURATION_AUDIENCE_FRIENDS_ONLY,
	[PrivacyType.Private] = GAME_CONFIGURATION_AUDIENCE_PRIVATE,
}
local byPrivacyType = {
	[PrivacyType.Public] = PrivacyType.Public,
	[PrivacyType.FriendsOnly] = PrivacyType.FriendsOnly,
	[PrivacyType.Private] = PrivacyType.Private,
}

local function getAudience(p) -- 1 equivalent call inferred from this helper
	if p == nil then
		return nil
	end

	if p.audiences == nil then
		local privacyType = p.privacyType
		return if privacyType ~= nil then byPrivacyType[privacyType] else nil
	end

	return UniverseConfiguration.getPrivacyTypeForAudiences(p.audiences)
end

local function getAudienceText(p)
	if p == nil then
		return nil
	end
	local audience = getAudience(p) -- inferred equivalent call
	return if audience ~= nil then audienceTextByPrivacyType[audience] else nil
end

local function getDescriptorDisplayName(ageRecommendationDetails) -- 1 equivalent call inferred from this helper
	local experienceDescriptorUsages = ageRecommendationDetails and ageRecommendationDetails.experienceDescriptorUsages
	local items = experienceDescriptorUsages and experienceDescriptorUsages.items
	local item = items and items[1]
	local descriptorDisplayName = item and item.descriptorDisplayName
	return if descriptorDisplayName ~= nil and descriptorDisplayName ~= "" then descriptorDisplayName else nil
end

local function getContentRatingText(p)
	local ageRecommendationDetails = p and p.ageRecommendationDetails
	local ageRecommendationSummary = ageRecommendationDetails and ageRecommendationDetails.ageRecommendationSummary
	local ageRecommendation = ageRecommendationSummary and ageRecommendationSummary.ageRecommendation
	if ageRecommendation == nil then
		return nil
	end
	local kind = ageRecommendation.displayName
	if kind == nil or kind == "" then
		kind = ageRecommendation.contentMaturity
	end
	if kind == nil or kind == "" then
		return kind
	end
	local descriptorDisplayName = getDescriptorDisplayName(ageRecommendationDetails) -- inferred equivalent call
	return if descriptorDisplayName ~= nil then `{kind} - {descriptorDisplayName}` else kind
end

local function getProvisionalRatingText(p) -- 1 equivalent call inferred from this helper
	local ageRecommendationDetails = p and p.ageRecommendationDetails
	local ageRecommendationSummary = ageRecommendationDetails and ageRecommendationDetails.ageRecommendationSummary
	local ageRecommendation = ageRecommendationSummary and ageRecommendationSummary.ageRecommendation
	local displayName = ageRecommendation and ageRecommendation.displayName
	return if displayName ~= nil and displayName ~= "" then displayName else nil
end

local function getProvisionalRatingDescriptor(p) -- 1 equivalent call inferred from this helper
	local ageRecommendationDetails = p and p.ageRecommendationDetails
	local experienceDescriptorUsages = ageRecommendationDetails and ageRecommendationDetails.experienceDescriptorUsages
	local experienceDescriptorUsage = experienceDescriptorUsages and experienceDescriptorUsages[1]
	local descriptorDisplayName = experienceDescriptorUsage and experienceDescriptorUsage.descriptorDisplayName
	return if descriptorDisplayName ~= nil and descriptorDisplayName ~= "" then descriptorDisplayName else nil
end

local function getContentMaturityText(p, p2, flag: boolean)
	if flag then
		local provisionalRatingText = getProvisionalRatingText(p2) -- inferred equivalent call
		if provisionalRatingText ~= nil then
			local provisionalRatingDescriptor = getProvisionalRatingDescriptor(p2) -- inferred equivalent call
			if provisionalRatingDescriptor ~= nil then
				return (`{provisionalRatingText} - {provisionalRatingDescriptor}`)
			end
			return provisionalRatingText
		end
	end

	return getContentRatingText(p)
end

return {
	AudienceTextByPrivacyType = audienceTextByPrivacyType,
	UNKNOWN_AUDIENCE_TEXT = GAME_CONFIGURATION_AUDIENCE_UNKNOWN,
	getAudience = getAudience,
	getAudienceText = getAudienceText,
	getContentRatingText = getContentRatingText,
	getContentMaturityText = getContentMaturityText,
	getProvisionalRatingText = getProvisionalRatingText,
	getProvisionalRatingDescriptor = getProvisionalRatingDescriptor,
}