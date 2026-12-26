local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Game = require(parent.DataHydration).Game
local refreshPublishEligibility = require(script.Parent.refreshPublishEligibility)
local refreshAdCampaignEligibility = require(script.Parent.refreshAdCampaignEligibility)
local FFlagEnableBuildAdPromotion = require(BuildExperience.Flags.FFlagEnableBuildAdPromotion)

local function rehydrateGameMetadata(p: number)
	local text = tostring(p)

	Game.getGameInfoStore().fetchGameInfo(text)
	Game.getGameMediaStore().fetchGameMedia(text)
	refreshPublishEligibility(p)
	if FFlagEnableBuildAdPromotion then
		refreshAdCampaignEligibility(p)
	end
end

return rehydrateGameMetadata