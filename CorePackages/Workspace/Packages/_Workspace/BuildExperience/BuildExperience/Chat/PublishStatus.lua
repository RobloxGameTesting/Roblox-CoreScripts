local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)

local useSessionSummary = require(script.Parent.useSessionSummary)

local function isPublishLatest(isActive: boolean, hasPublishedTurn: boolean): boolean -- 1 equivalent call inferred from this helper
	return isActive or hasPublishedTurn
end

local function usePublishStatus(data)
	local fetchSummary = React.useMemo(function()
		return UniverseConfiguration.getUniverseConfigurationStore().getAndFetchSummary(data.universeId)
	end, { data.universeId })
	local signalState = SignalsReact.useSignalState(fetchSummary.data)
	local signalState2
	if FFlagBuildExperienceModelPicker then
		signalState2 = SignalsReact.useSignalState(LocalUserIdStore.getCurrentUserId)
	end
	local session = React.useMemo(function()
		return CreatorAgentChat.getCreatorAgentChatStore().getSessionForProject(
			data.universeId,
			data.placeId,
			data.sessionId
		)
	end, { data.universeId, data.placeId, data.sessionId, signalState2 })
	local hasPublishedTurn = useSessionSummary(session).hasPublishedTurn
	local isActive = signalState ~= nil and signalState.isActive

	return {
		hasPublishedTurn = hasPublishedTurn,
		hasPublishedVersion = isActive,
		isPublishLatest = isPublishLatest(isActive, hasPublishedTurn), -- inferred equivalent call
	}
end

return {
	isPublishLatest = isPublishLatest,
	usePublishStatus = usePublishStatus,
}