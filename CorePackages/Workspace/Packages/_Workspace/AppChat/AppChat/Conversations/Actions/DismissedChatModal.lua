local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Rodux = require(parent.Rodux)
local AppChatNetworking = require(parent.AppChatNetworking)

return Rodux.makeActionCreator(script.Name, function(modalSequence, key: string?)
	return {
		key = key,
		modalSequence = modalSequence,
	}
end)