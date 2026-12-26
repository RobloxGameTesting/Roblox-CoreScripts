local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Conversation = require(AppChat.Models.Conversation)
local Immutable = require(parent.AppCommonLib).Immutable

return function(dict, data)
	if data.conversationType == Conversation.Type.ONE_TO_ONE_CONVERSATION then
		local idForFakeOneOnOne = Conversation.IdForFakeOneOnOne(data.participants)
		if dict[idForFakeOneOnOne] ~= nil then
			dict = Immutable.Set(dict, idForFakeOneOnOne, nil)
		end
	end

	if not dict[data.id] then
		return Immutable.Set(dict, data.id, data)
	end

	return dict
end