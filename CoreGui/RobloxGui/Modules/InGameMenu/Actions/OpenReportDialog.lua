local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("OPEN_REPORT_DIALOG", function(userId, userName)
	return {
		userId = userId,
		userName = userName,
	}
end)