local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)

local function getMessageKey(data) -- 2 equivalent calls inferred from this helper
	if data.kind == "assistant_turn" then
		local assistantTurnAnchorKey = chatTypes.makeAssistantTurnAnchorKey(data.sessionId, data.endSequenceId)
		if assistantTurnAnchorKey ~= nil then
			return assistantTurnAnchorKey
		end
		if data.turnKey ~= nil then
			return `turn:{data.turnKey}`
		end
	end
	if data.id ~= nil then
		return `message:{data.id}`
	end
	return nil
end

local function getMessageIndexByKey(items)
	local messageIndex = {}
	for k, item in items do
		local messageKey = getMessageKey(item) -- inferred equivalent call
		if messageKey ~= nil then
			messageIndex[messageKey] = k
		end
	end
	return messageIndex
end

local function getLastMessageKey(list)
	for i = #list, 1, -1 do
		local item = list[i]

		local v
		if item.kind == "assistant_turn" then
			v = not item.isDone or item.isOptimisticallyCancelled == true
		else
			v = item.id ~= nil
				and string.sub(item.id, -#chatTypes.PENDING_USER_MESSAGE_ID_SUFFIX) == chatTypes.PENDING_USER_MESSAGE_ID_SUFFIX
		end

		local messageKey = if v then nil else getMessageKey(item) -- inferred equivalent call
		if messageKey ~= nil then
			return messageKey
		end
	end
	return nil
end

return {
	getMessageKey = getMessageKey,
	getMessageIndexByKey = getMessageIndexByKey,
	getLastMessageKey = getLastMessageKey,
}