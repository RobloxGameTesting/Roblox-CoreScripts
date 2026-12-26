local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpService = game:GetService("HttpService")

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local adCampaignEligibilityUtils = require(BuildExperience.Components.Ads.adCampaignEligibilityUtils)

local function isCompletedEligibilityToolCall(data): boolean -- 1 equivalent call inferred from this helper
	return data ~= nil
		and data.title == "check_ad_campaign_eligibility"
		and data.status == "completed"
		and type(data.toolCallId) == "string"
		and data.toolCallId ~= ""
end

local function decodeCompletedEligibility(data)
	if not isCompletedEligibilityToolCall(data) or data.content == nil then -- inferred equivalent call
		return nil
	end
	for _, v in data.content do
		local content = v.content
		if v.type == "content" and content ~= nil and content.type == "text" and type(content.text) == "string" then
			local success, result = pcall(HttpService.JSONDecode, HttpService, content.text)
			if success then
				local adCampaignEligibilityResult = CreatorAgentChat.decodeAdCampaignEligibilityResult(result)
				if adCampaignEligibilityResult ~= nil then
					return adCampaignEligibilityResult
				end
			end
		end
	end
	return nil
end

local function getCardOffers(data)
	if data == nil or not data.userEligible or not data.universeEligible or data.cardType == "none" then
		return nil
	end
	return adCampaignEligibilityUtils.getSelectableOffers(data)
end

return {
	isCompletedEligibilityToolCall = isCompletedEligibilityToolCall,
	decodeCompletedEligibility = decodeCompletedEligibility,
	getCardOffers = getCardOffers,
}