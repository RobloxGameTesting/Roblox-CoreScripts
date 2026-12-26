local FFlagBuildAgentAdCampaignCard = require(script.Parent.FFlagBuildAgentAdCampaignCard)

local parent = script:FindFirstAncestor("BuildExperience").Parent

return require(parent.SharedFlags).FFlagBuildAgentAdCampaignToolCallStatusFallback and FFlagBuildAgentAdCampaignCard