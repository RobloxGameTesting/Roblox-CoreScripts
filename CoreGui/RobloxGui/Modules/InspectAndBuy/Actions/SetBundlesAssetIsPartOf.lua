local CorePackages = game:GetService("CorePackages")
local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(assetId, bundleIds)
	return {
		assetId = assetId,
		bundleIds = bundleIds,
	}
end)