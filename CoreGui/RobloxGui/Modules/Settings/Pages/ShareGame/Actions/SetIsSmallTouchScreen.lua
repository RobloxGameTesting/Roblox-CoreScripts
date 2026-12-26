local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(isSmallTouchScreen)
	return { isSmallTouchScreen = isSmallTouchScreen }
end)