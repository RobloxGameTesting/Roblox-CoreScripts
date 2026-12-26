local Message = require(script.Parent.Message)

local function mapTextChatMessage(p, p2: string)
	if p.TextSource then
		return Message.createUserMessageFromTextChatMessage(p, p2)
	end
	return Message.createSystemMessageFromTextChatMessage(p)
end

local function mapSendingMessage(p, p2: string)
	return Message.createUserMessageFromTextChatMessage(p, p2)
end

local function applyMessage(items, p)
	for index, item in items do
		if item.messageId == p.messageId then
			local clone = table.clone(items)
			if p.content == "" then
				table.remove(clone, index)
			else
				clone[index] = p
			end
			return clone
		end
	end

	if p.content == "" then
		return items
	end

	local clone = table.clone(items)
	table.insert(clone, p)
	return clone
end

return {
	mapTextChatMessage = mapTextChatMessage,
	mapSendingMessage = mapSendingMessage,
	applyMessage = applyMessage,
}