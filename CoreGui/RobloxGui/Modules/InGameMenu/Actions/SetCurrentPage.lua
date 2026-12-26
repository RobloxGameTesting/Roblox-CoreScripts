local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator("SET_CURRENT_PAGE", function(newPage)
	return { newPage = newPage }
end)