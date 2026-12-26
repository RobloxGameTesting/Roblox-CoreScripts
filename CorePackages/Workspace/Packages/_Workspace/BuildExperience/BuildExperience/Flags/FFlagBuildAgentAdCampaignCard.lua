local parent = script:FindFirstAncestor("BuildExperience").Parent
local FFlagEnablePaidAds = require(script.Parent.FFlagEnablePaidAds)
local FFlagBuildAgentAdCampaignCard = require(parent.SharedFlags).FFlagBuildAgentAdCampaignCard

return FFlagBuildAgentAdCampaignCard and FFlagEnablePaidAds