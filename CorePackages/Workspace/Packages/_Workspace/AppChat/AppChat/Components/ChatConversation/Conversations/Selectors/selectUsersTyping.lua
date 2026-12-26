local AppChat = script:FindFirstAncestor("AppChat")

local getDeepValue = require(AppChat.Utils.getDeepValue)

return function(p, value)
	local deepValue = getDeepValue(p, string.format("ChatAppReducer.Conversations.%s", value or ""))
	if not deepValue or not deepValue.usersTyping or not p.Users then
		return {}
	end

	local usersTyping = deepValue.usersTyping
	local users = p.Users

	local users2 = {}
	for localUserId, v in pairs(usersTyping) do
		if localUserId ~= p.LocalUserId and v then
			table.insert(users2, users[localUserId])
		end
	end

	return users2
end