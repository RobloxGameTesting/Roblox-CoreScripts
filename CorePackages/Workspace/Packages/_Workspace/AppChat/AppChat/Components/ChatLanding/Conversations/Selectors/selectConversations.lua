local AppChat = script:FindFirstAncestor("AppChat")

local getDeepValue = require(AppChat.Utils.getDeepValue)
local populateConversationWithState = require(AppChat.Conversations.populateConversationWithState)

local function conversationSortPredicate(p, p2): boolean
	if p.unixTime and p2.unixTime then
		return p.unixTime > p2.unixTime
	elseif not p.unixTime and not p2.unixTime then
		return string.lower(p.title) < string.lower(p2.title)
	end
	return (p.unixTime or p2.unixTime) == p.unixTime
end

local lastDeepValue, v
return function(p)
	local deepValue = getDeepValue(p, "ChatAppReducer.Conversations")
	if not deepValue then
		return {}
	end

	if deepValue == lastDeepValue then
		return v
	end
	local result = {}
	for _, v2 in pairs(deepValue) do
		local result2 = populateConversationWithState(p, v2)
		table.insert(result, result2)
	end

	table.sort(result, conversationSortPredicate)

	lastDeepValue = deepValue
	v = result

	return result
end