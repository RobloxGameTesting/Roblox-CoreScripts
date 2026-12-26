local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("INCREMENT_CONTROLLER_BAR_COUNT", function()
	return {}
end)