local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RoactPaginator = require(AppChat.SocialLibraries).RoactPaginator
local Promise = require(parent.Promise)

local fetchConversationsByPage = require(AppChat.Conversations.Thunks.fetchConversationsByPage)

return function(callback)
	return {
		[RoactPaginator.fetchInit] = function()
			return callback(fetchConversationsByPage())
		end,

		[RoactPaginator.fetchWithCursor] = function(p)
			return Promise.new(function(resolve)
				coroutine.wrap(function()
					local success, v, v2 = callback(fetchConversationsByPage(p)):await()
					if success then
						resolve(v, v2)
					else
						resolve(nil, p)
					end
				end)()
			end)
		end,
	}
end