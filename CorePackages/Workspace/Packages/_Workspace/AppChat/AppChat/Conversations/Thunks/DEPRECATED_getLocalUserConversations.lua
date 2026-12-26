local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local NetworkingChat = require(AppChat.Http.NetworkingChat)
local Promise = require(parent.Promise)
local RoduxNetworking = require(AppChat.Http.RoduxNetworking)

local processConversations = require(script.Parent.processConversations)

return function(p, p2)
	return function(object)
		local status = NetworkingChat.GetUserConversations.getStatus(object:getState(), p)

		if status == RoduxNetworking.Enum.NetworkStatus.Fetching then
			return Promise.resolve()
		end

		return object:dispatch(NetworkingChat.GetUserConversations.API(p, p2))
			:andThen(function(p)
				local responseBody = p.responseBody

				object:dispatch(processConversations(responseBody))
			end)
			:catch(function(err)
				warn("NetworkingChat failure in DEPRECATED_getLocalUserConversations, Status: " .. tostring(err))
			end)
	end
end