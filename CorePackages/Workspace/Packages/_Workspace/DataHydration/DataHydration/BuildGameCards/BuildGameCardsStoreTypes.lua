local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Signals = require(parent.Signals)

local requestBuildGameCards = require(DataHydration.CreatorAgentChat.BuildGameCards.requestBuildGameCards)

return {
	BuildGameCardsStatus = {
		Idle = "Idle",
		Loading = "Loading",
		Succeeded = "Succeeded",
		Failed = "Failed",
	},
}