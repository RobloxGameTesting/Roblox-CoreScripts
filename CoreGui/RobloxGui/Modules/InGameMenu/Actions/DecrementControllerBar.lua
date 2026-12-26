local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("DECREMENT_CONTROLLER_BAR_COUNT", function()
	return {}
end)