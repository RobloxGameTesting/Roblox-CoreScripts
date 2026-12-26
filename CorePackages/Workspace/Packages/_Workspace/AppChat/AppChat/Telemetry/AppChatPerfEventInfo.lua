local AppChat = script:FindFirstAncestor("AppChat")

local AppChatPerfEvent = require(AppChat.Telemetry.AppChatPerfEvent)
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)

local dict = {
	ChatLandingTTI = {
		baseName = "AppChat_TTI_ChatLanding",
		page = "ChatLanding",
	},
	ChatConversationTTI = {
		baseName = "AppChat_TTI_ChatConversation",
		page = "ChatConversation",
	},
	MessageSendTTI = {
		baseName = "AppChat_TTI_MessageSend",
		page = "ChatConversation",
	},
	MessageReceiveTTI = {
		baseName = "AppChat_TTI_MessageReceive",
		page = "ChatConversation",
	},
}

local dict2 = {
	ScrollConversationList = {
		name = "AppChat_Scroll_ConversationList",
		parentTTI = AppChatPerfEvent.ChatLandingTTI,
	},
	PaginationConversationList = {
		name = "AppChat_Pagination_ConversationList",
		parentTTI = AppChatPerfEvent.ChatLandingTTI,
	},

	ScrollMessageList = {
		name = "AppChat_Scroll_MessageList",
		parentTTI = AppChatPerfEvent.ChatConversationTTI,
	},
	PaginationMessageList = {
		name = "AppChat_Pagination_MessageList",
		parentTTI = AppChatPerfEvent.ChatConversationTTI,
	},
	MessageSendToPendingRender = {
		name = "AppChat_Message_SendToPendingRender",
		parentTTI = AppChatPerfEvent.ChatConversationTTI,
	},
	MessageSendResponseToFinalRender = {
		name = "AppChat_Message_SendResponseToFinalRender",
		parentTTI = AppChatPerfEvent.ChatConversationTTI,
	},
	MessageSendToFinalRender = {
		name = "AppChat_Message_SendToFinalRender",
		parentTTI = AppChatPerfEvent.ChatConversationTTI,
	},
	MessageReceiveToRender = {
		name = "AppChat_Message_ReceiveToRender",
		parentTTI = AppChatPerfEvent.ChatConversationTTI,
	},

	TopBarRenderInterval = {
		name = "AppChat_TopBar_RenderInterval",
		parentTTI = AppChatPerfEvent.ChatLandingTTI,
	},
}

local function isTTIEvent(key): boolean
	return dict[key] ~= nil
end

local function isIntervalEvent(key): boolean
	return dict2[key] ~= nil
end

local function getTTIBaseName(key) -- 1 equivalent call inferred from this helper
	return dict[key].baseName
end

local function getTTIPage(key)
	return dict[key].page
end

local function getTTICategory(): string
	return "AppChat"
end

local function buildTTIEventName(p, p2, flag: boolean)
	local ttiBaseName = getTTIBaseName(p) -- inferred equivalent call
	local placementInExperience = ChatPlacementContext.isPlacementInExperience(p2)
	local text = placementInExperience and "_InExp" or "_UA"
	local text2 = flag and "_Cold" or "_Warm"
	return ttiBaseName .. text .. text2
end

local function getIntervalName(key)
	return dict2[key].name
end

local function getParentTTI(key)
	return dict2[key].parentTTI
end

local function getIntervalsForTTI(parentTTI)
	local intervals = {}
	for interval, v in dict2 do
		if v.parentTTI == parentTTI then
			table.insert(intervals, interval)
		end
	end
	return intervals
end

return {
	Events = AppChatPerfEvent,
	TTI_CATEGORY = "AppChat",

	isTTIEvent = isTTIEvent,
	isIntervalEvent = isIntervalEvent,
	getTTIBaseName = getTTIBaseName,
	getTTIPage = getTTIPage,
	getTTICategory = getTTICategory,
	buildTTIEventName = buildTTIEventName,
	getIntervalName = getIntervalName,
	getParentTTI = getParentTTI,
	getIntervalsForTTI = getIntervalsForTTI,
}