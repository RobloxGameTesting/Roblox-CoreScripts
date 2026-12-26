local function getConversationIds(items)
	local conversationIds = {}
	for k, item in items do
		conversationIds[k] = tostring(item.id)
	end
	return conversationIds
end

return getConversationIds