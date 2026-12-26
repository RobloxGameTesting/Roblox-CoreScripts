local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)

local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)

local processConversations = require(script.Parent.processConversations)

return function(list)
	return function(object)
		if not list or #list == 0 then
			return Promise.resolve({})
		end
		local list2 = {}
		local GET_CONVERSATIONS = AppChatNetworking.Constants.PageSize.GET_CONVERSATIONS
		for i = 1, #list, GET_CONVERSATIONS do
			local range = Cryo.List.getRange(list, i, i + GET_CONVERSATIONS - 1)
			table.insert(list2, object:dispatch(AppChatNetworking.rodux.MultiGetConversationDetails.API(range)))
		end
		local promise = Promise.all(list2):andThen(function(p)
			return Cryo.List.foldLeft(p, function(p, p2)
				local conversations = p2 and p2.responseBody and p2.responseBody.conversations
				if not conversations then
					return p
				end
				return Cryo.List.join(p, conversations)
			end, {})
		end)
		return promise:tap(function(p)
			object:dispatch(processConversations(p))
		end)
	end
end