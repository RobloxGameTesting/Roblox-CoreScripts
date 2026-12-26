local CorePackages = game:GetService("CorePackages")
local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(viewingDetails, assetId)
	return {
		viewingDetails = viewingDetails,
		assetId = assetId,
	}
end)