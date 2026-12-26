local CorePackages = game:GetService("CorePackages")
local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(tryingOn, assetId, assetTypeId)
	return {
		tryingOn = tryingOn,
		assetId = assetId,
		assetTypeId = assetTypeId,
	}
end)