local AppChat = script:FindFirstAncestor("AppChat")

local result = require(AppChat.Logger):new(script.Name)

local seedConversationTopModalSduiPayload = require(script.Parent.seedConversationTopModalSduiPayload)

local function seedConversationTopModalFromRequest(object, p: string)
	return object:andThen(function(p2)
		local responseBody = p2 and p2.responseBody

		local success, result2 = pcall(seedConversationTopModalSduiPayload, responseBody and responseBody.sdui, p)
		if not success then
			result:warning(`Error seeding conversationTopModal SDUI payload: {tostring(result2)}`)
		end
		return p2
	end)
end

return seedConversationTopModalFromRequest