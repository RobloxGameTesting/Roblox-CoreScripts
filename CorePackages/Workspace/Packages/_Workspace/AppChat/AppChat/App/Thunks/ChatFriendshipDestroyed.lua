local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local AppCommonLib = require(parent.AppCommonLib)
local UserLib = require(parent.UserLib)

local Immutable = AppCommonLib.Immutable
local UpdateUsers = UserLib.Thunks.UpdateUsers

local getConversationMetadata = AppChatNetworking.rodux.GetConversationMetadata

return function(key)
	return function(object)
		local user = object:getState().Users[key]
		if user then
			local result = Immutable.Set(user, "isFriend", false)
			object:dispatch(UpdateUsers({ result }))
			object:dispatch(getConversationMetadata.API())
		end
	end
end