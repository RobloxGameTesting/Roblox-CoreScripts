local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Promise = require(parent.Promise)

local SendMessagePolicy = {}
SendMessagePolicy.__index = SendMessagePolicy

function SendMessagePolicy:onBeforeSendingMessage(_) end

function SendMessagePolicy:sendMessage(_)
	return Promise.reject("Not implemented")
end

function SendMessagePolicy:onSuccess(_, p)
	return p
end

function SendMessagePolicy:onFailure(_, p)
	return p
end

return SendMessagePolicy