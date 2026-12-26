local HttpService = game:GetService("HttpService")
local BuildExperience = script:FindFirstAncestor("BuildExperience")
local GetAdsCampaignDeepLinkStore = require(BuildExperience.Stores.GetAdsCampaignDeepLinkStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function requestAdsCampaign(universeId: number)
	local requestId = HttpService:GenerateGUID(false)
	GetAdsCampaignDeepLinkStore(false).begin(requestId, universeId)
	sendBuildExperienceEvent("AD_CAMPAIGN_DEEP_LINK_RECEIVED", { universeId = universeId }, {
		requestId = requestId,
	})
end

return requestAdsCampaign