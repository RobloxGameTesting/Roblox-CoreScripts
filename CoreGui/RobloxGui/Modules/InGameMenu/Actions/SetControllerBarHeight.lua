local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_CONTROLLER_BAR_HEIGHT", function(controllerBarHeight)
	return { controllerBarHeight = controllerBarHeight }
end)