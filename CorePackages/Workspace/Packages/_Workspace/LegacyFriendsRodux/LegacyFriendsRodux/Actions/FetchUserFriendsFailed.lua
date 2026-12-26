local LegacyFriendsRodux = script:FindFirstAncestor("LegacyFriendsRodux")
local parent = LegacyFriendsRodux.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(userId, response)
	return {
		userId = userId,
		response = response,
	}
end)