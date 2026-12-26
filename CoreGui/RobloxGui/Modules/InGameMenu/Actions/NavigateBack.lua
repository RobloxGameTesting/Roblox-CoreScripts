local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("NAVIGATE_BACK", function()
	return {}
end)