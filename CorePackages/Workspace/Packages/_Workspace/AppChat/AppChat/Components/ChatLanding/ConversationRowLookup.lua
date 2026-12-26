local function mark(instance, conversationId: string?)
	instance:SetAttribute("ConversationId", conversationId)
end

local function getConversationId(guiObject) -- 1 equivalent call inferred from this helper
	local conversationId = guiObject:GetAttribute("ConversationId")
	return if type(conversationId) == "string" then conversationId else nil
end

local function onConversationChanged(object, callback)
	local conversationIdChangedConnection = object:GetAttributeChangedSignal("ConversationId"):Connect(callback)
	return function()
		conversationIdChangedConnection:Disconnect()
	end
end

local function isInVisibleWindow(guiObject, instance): boolean
	local guiObject2 = guiObject
	while guiObject2 ~= nil and guiObject2 ~= instance do
		if guiObject2:IsA("GuiObject") and not guiObject2.Visible then
			return false
		end
		guiObject2 = guiObject2.Parent
	end

	if instance.AbsoluteWindowSize.Y <= 0 then
		return true
	end
	local y = instance.AbsolutePosition.Y
	local y2 = y + instance.AbsoluteWindowSize.Y
	local y3 = guiObject.AbsolutePosition.Y

	local y4 = math.max(guiObject.AbsoluteSize.Y, 1)
	return y < y3 + y4 and y3 < y2
end

local function findVisibleRow(instance, p: string)
	for _, guiObject in instance:GetDescendants() do
		if
			guiObject:IsA("GuiObject")
			and getConversationId(guiObject) == p -- inferred equivalent call
			and isInVisibleWindow(guiObject, instance)
		then
			return guiObject
		end
	end
	return nil
end

return table.freeze({
	findVisibleRow = findVisibleRow,
	getConversationId = getConversationId,
	mark = mark,
	onConversationChanged = onConversationChanged,
})