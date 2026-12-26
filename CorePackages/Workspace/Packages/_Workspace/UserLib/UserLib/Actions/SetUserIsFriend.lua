local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(userId, isFriend)
	return {
		userId = userId,
		isFriend = isFriend,
	}
end)