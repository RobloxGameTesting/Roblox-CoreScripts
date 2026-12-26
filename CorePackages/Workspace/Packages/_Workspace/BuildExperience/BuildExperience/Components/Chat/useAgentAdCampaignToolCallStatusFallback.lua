local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Players = game:GetService("Players")

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local AdCampaignToolCallStatus = require(parent.DataHydration.AdCampaignToolCallStatus)
local chatTypes = require(BuildExperience.Chat.chatTypes)

local computed = Signals.createComputed(function()
	return {
		cardStates = {},
		pendingToolCallIds = {},
	}
end)

local function toolCallIdsKey(list): string -- 1 equivalent call inferred from this helper
	return table.concat(list, "\0")
end

local function useAgentAdCampaignToolCallStatusFallback(value, p: number?)
	local localPlayer = Players.LocalPlayer
	local v = p or (if localPlayer ~= nil and localPlayer.UserId > 0 then localPlayer.UserId else nil)
	local adCampaignToolCallStatusStore = AdCampaignToolCallStatus.getAdCampaignToolCallStatusStore(false)
	local key = toolCallIdsKey(value) -- inferred equivalent call
	local ref = React.useRef({ key = "", value = {} })
	if ref.current.key ~= key then
		ref.current = { key = key, value = table.clone(value) }
	end
	local value2 = ref.current.value
	local computed2 = React.useMemo(function()
		if v == nil or #value2 == 0 then
			return computed
		end
		return Signals.createComputed(function(p)
			local cardStates = {}
			local pendingToolCallIds = {}
			for _, v2 in value2 do
				local fetchToolCallStatus = adCampaignToolCallStatusStore.getAndFetchToolCallStatus(v, v2)
				local data = fetchToolCallStatus.data(p)
				local status = fetchToolCallStatus.status(p)
				if status == "NotReady" then
					pendingToolCallIds[v2] = true
				elseif status == "Ready" and data ~= nil then
					if data.campaignId ~= nil then
						cardStates[v2] = {
							campaignId = data.campaignId,
							variant = nil,
							campaignStartDate = nil,
							campaignEndDate = nil,
						}
					elseif data.status == "processing" or data.status == "created" then
						pendingToolCallIds[v2] = true
					end
				end
			end
			return {
				cardStates = cardStates,
				pendingToolCallIds = pendingToolCallIds,
			}
		end)
	end, { adCampaignToolCallStatusStore, v, value2 })
	local signalState = SignalsReact.useSignalState(computed2)
	local ref2 = React.useRef({})
	React.useEffect(function()
		if v == nil or next(signalState.pendingToolCallIds) == nil then
			return
		end
		local current = ref2.current
		for k in current do
			if signalState.pendingToolCallIds[k] == nil then
				current[k] = nil
			end
		end
		local threadSet = {}
		for k in signalState.pendingToolCallIds do
			local v2 = current[k] or 0
			if v2 >= 3 then
				continue
			end
			local duration = 5 * 2 ^ v2
			local thread
			thread = task.delay(duration, function()
				if thread ~= nil then
					threadSet[thread] = nil
				end
				local toolCallStatus = adCampaignToolCallStatusStore.getToolCallStatus(v, k)
				local data = toolCallStatus.data(false)

				if
					toolCallStatus.status(false) == "Ready"
					and data ~= nil
					and data.campaignId == nil
					and (data.status == "processing" or data.status == "created")
				then
					current[k] = v2 + 1
					adCampaignToolCallStatusStore.fetchToolCallStatus(v, k)
				end
			end)
			if thread ~= nil then
				threadSet[thread] = true
			end
		end
		return function()
			for thread in threadSet do
				task.cancel(thread)
			end
		end
	end, { signalState, v, adCampaignToolCallStatusStore })
	return signalState
end

return useAgentAdCampaignToolCallStatusFallback