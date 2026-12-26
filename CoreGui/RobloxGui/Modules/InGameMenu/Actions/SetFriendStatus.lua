local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_FRIEND_STATUS", function(userId, friendStatus)
	return {
		userId = userId,
		friendStatus = friendStatus,
	}
end)