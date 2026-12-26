local AppChat = script:FindFirstAncestor("AppChat")
local populateUserWithState = require(AppChat.Users.populateUserWithState)
local Logger = require(script.Parent.Parent.Logger)

return function(p, items, dict)
	local users = p.Users

	local result = {}

	for k, item in pairs(items) do
		local user = users[item]
		local v = if dict then dict[k] else nil
		if user then
			local result2 = populateUserWithState(p, user, v)
			result[user.id] = result2
		else
			Logger:warning("user is required in selectChatUserEntryModelList")
		end
	end

	return result
end