local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)

local GetUnreadMessageCountStore = require(AppChat.Stores.GetUnreadMessageCountStore)

local function handleGetConversationMetadataSucceeded(p)
	GetUnreadMessageCountStore(false).receivedConversationMetadata(p.responseBody)
end

local dict = {
	[AppChatNetworking.rodux.GetConversationMetadata.Succeeded.name] = handleGetConversationMetadataSucceeded,
}

local function SignalsUnreadMessageCountMiddleware(callback, _)
	return function(p)
		local result = callback(p)

		local fn = dict[p.type]
		if fn then
			fn(p)
		end

		return result
	end
end

return SignalsUnreadMessageCountMiddleware