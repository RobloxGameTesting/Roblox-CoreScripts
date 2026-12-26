local CorePackages = game:GetService("CorePackages")
local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(id, isFavorite)
	return {
		id = id,
		isFavorite = isFavorite,
	}
end)