local DataHydration = script:FindFirstAncestor("DataHydration")

local BuildGameCardsStoreTypes = require(script.BuildGameCardsStoreTypes)
local createBuildGameCardsStore = require(script.createBuildGameCardsStore)
local requestBuildGameCards = require(DataHydration.CreatorAgentChat.BuildGameCards.requestBuildGameCards)

return {
	BuildGameCardsStatus = BuildGameCardsStoreTypes.BuildGameCardsStatus,
	createBuildGameCardsStore = createBuildGameCardsStore,
	getBuildGameCardsStore = require(script.getBuildGameCardsStore),
	requestBuildGameCards = requestBuildGameCards,
}