local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local result = require(AppChat.Logger):new(script.Name)

local GetMessageReactionsStore = require(AppChat.Stores.GetMessageReactionsStore)

local function fetchMessageReactions(p: string, list)
	return AppChatNetworking.http.GetMessages(nil, p, list, { include_reactions = true }):andThen(function(p)
		if p.responseBody then
			GetMessageReactionsStore(false).ingestMessageReactions(p.responseBody.messages)
		end
	end)
		:catch(function(err)
			result:warning(
				"Failed to fetch reactions for conversationId: {}, messageIds: {}, error: {}",
				p,
				table.concat(list, ","),
				tostring(err)
			)
		end)
end

return fetchMessageReactions