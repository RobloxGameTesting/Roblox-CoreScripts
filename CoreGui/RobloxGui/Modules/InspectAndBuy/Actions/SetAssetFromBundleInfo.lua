local CorePackages = game:GetService("CorePackages")
local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(assetId, bundleInfo)
	return {
		assetId = assetId,
		bundleInfo = bundleInfo,
	}
end)