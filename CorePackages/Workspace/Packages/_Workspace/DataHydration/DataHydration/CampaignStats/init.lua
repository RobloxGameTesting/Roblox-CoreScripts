local CampaignStatsTypes = require(script.CampaignStatsTypes)

return {
	createCampaignStatsStore = require(script.createCampaignStatsStore),
	getCampaignStatsStore = require(script.getCampaignStatsStore),
	CampaignStatsTypes = CampaignStatsTypes,
	WINDOW_DAYS = require(script.CampaignStatsConstants).WINDOW_DAYS,
}