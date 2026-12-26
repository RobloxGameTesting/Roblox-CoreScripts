local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Promise = require(parent.Promise)

local GetConversationPageDataHydration = require(AppChat.Stores.GetConversationPageDataHydration)

local function fetchConversationListPageToSignals(p)
	local cursor = if p ~= nil then p.cursor else nil
	GetConversationPageDataHydration.fetchPage(cursor)

	return Promise.resolve(nil)
end

return fetchConversationListPageToSignals