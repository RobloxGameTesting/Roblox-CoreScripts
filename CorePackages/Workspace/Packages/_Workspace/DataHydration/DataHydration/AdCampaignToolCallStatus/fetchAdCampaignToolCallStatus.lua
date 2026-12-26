local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local AdCampaignToolCallStatusStoreTypes = require(script.Parent.AdCampaignToolCallStatusStoreTypes)

local function fetchAdCampaignToolCallStatus(toolCallId: string, _: number)
	local creatorAgentChatStore = CreatorAgentChat.getCreatorAgentChatStore(false)
	return HttpClient.asPromise(creatorAgentChatStore.adCampaignToolCallStatus({
		toolCallId = toolCallId,
	}))
end

return fetchAdCampaignToolCallStatus