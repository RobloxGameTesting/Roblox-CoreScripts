local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local model = require(script.Parent.Parent.Types.model)
local acpSession = require(script.Parent.Parent.Types.acpSession)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset
local FFlagBuildExperiencePromptQueue = require(script.Parent.Parent.FFlagBuildExperiencePromptQueue)

local function getNoQueueCapability(_)
	return nil
end

local function noopSetQueueCapability(_) end

local function createSessionScalarState(p: string?)
	local signal, setModels
	local signal2, setHasObservedModels
	if FFlagDataHydrationAccountReset then
		signal, setModels = Signals.createSignal(nil)
		signal2, setHasObservedModels = Signals.createSignal(false)
	end

	local getQueueCapability = getNoQueueCapability
	local setQueueCapability = noopSetQueueCapability
	if FFlagBuildExperiencePromptQueue then
		local signal3, v = Signals.createSignal(nil)
		getQueueCapability = signal3
		setQueueCapability = v
	end
	local signal3, setCasSessionId = Signals.createSignal(p)
	local signal4, setHasLoadedHistory = Signals.createSignal(false)
	local signal5, setNextHistoryPageToken = Signals.createSignal(nil)
	local signal6, setHistoryLoadInFlight = Signals.createSignal(false)
	local signal7, setInitialized = Signals.createSignal(false)
	local signal8, fn = Signals.createSignal(0)

	local signal9, fn2 = Signals.createSignal(nil)

	local function setLatestObservedHistorySequenceId(latestObservedHistorySequenceId: number?) -- 1 equivalent call inferred from this helper
		fn2(latestObservedHistorySequenceId)
	end

	local function noteHistorySequenceId(latestObservedHistorySequenceId: number?)
		if latestObservedHistorySequenceId == nil then
			return
		end
		local result = signal9(false)
		if result == nil or result < latestObservedHistorySequenceId then
			setLatestObservedHistorySequenceId(latestObservedHistorySequenceId) -- inferred equivalent call
		end
	end

	local function incrementAssistantTurnSequence()
		local v = signal8(false) + 1
		fn(v)
		return v
	end

	return {
		getModels = signal,
		hasObservedModels = signal2,
		setHasObservedModels = setHasObservedModels,
		setModels = setModels,
		getQueueCapability = getQueueCapability,
		setQueueCapability = setQueueCapability,
		getCasSessionId = signal3,
		setCasSessionId = setCasSessionId,
		getHasLoadedHistory = signal4,
		setHasLoadedHistory = setHasLoadedHistory,
		markHistoryLoaded = function()
			setHasLoadedHistory(true)
		end,
		getNextHistoryPageToken = signal5,
		setNextHistoryPageToken = setNextHistoryPageToken,
		getHistoryLoadInFlight = signal6,
		setHistoryLoadInFlight = setHistoryLoadInFlight,
		getInitialized = signal7,
		setInitialized = setInitialized,
		getAssistantTurnSequence = signal8,
		incrementAssistantTurnSequence = incrementAssistantTurnSequence,
		getLatestObservedHistorySequenceId = signal9,
		setLatestObservedHistorySequenceId = setLatestObservedHistorySequenceId,
		noteHistorySequenceId = noteHistorySequenceId,
	}
end

return { createSessionScalarState = createSessionScalarState }