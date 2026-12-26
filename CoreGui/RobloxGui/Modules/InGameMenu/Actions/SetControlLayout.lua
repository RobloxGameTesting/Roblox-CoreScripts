local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_CONTROL_LAYOUT", function(controlLayout)
	return { controlLayout = controlLayout }
end)