local function seedConversationStore(data, options, listStatus)
	data.clear()

	for _, option in pairs(options or {}) do
		data.upsertConversation(option)
	end

	if listStatus ~= nil then
		data.setListStatus(listStatus)
	end
end

return { seedConversationStore = seedConversationStore }