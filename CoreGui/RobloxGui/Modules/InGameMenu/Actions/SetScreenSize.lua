local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_SCREEN_SIZE", function(newScreenSize)
	return { newScreenSize = newScreenSize }
end)