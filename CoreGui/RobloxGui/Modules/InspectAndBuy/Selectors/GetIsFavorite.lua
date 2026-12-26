local Package = script.Parent.Parent
local IsDetailsItemPartOfBundleAndOffsale = require(Package.Selectors.IsDetailsItemPartOfBundleAndOffsale)
local UtilityFunctions = require(Package.UtilityFunctions)

return function(data)
	local assetId = data.detailsInformation.assetId
	if not assetId then
		return false
	end
	local detailsItemPartOfBundleAndOffsale = IsDetailsItemPartOfBundleAndOffsale(data)
	if detailsItemPartOfBundleAndOffsale == nil then
		return false
	end
	local asset = data.assets[assetId]
	if not asset then
		return false
	end

	if detailsItemPartOfBundleAndOffsale then
		local bundleId = UtilityFunctions.getBundleId(asset)
		return data.favorites.bundles[bundleId]
	end
	return data.favorites.assets[assetId]
end