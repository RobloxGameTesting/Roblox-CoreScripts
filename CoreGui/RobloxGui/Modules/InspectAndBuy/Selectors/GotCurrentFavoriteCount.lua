local CorePackages = game:GetService("CorePackages")
local retrievalStatus = require(CorePackages.Workspace.Packages.Http).Enum.RetrievalStatus
local Package = script.Parent.Parent
local IsDetailsItemPartOfBundleAndOffsale = require(Package.Selectors.IsDetailsItemPartOfBundleAndOffsale)
local UtilityFunctions = require(Package.UtilityFunctions)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getAssetFavoriteCount")
local inspectAndBuyKeyMapper2 = createInspectAndBuyKeyMapper("getBundleFavoriteCount")

return function(data): boolean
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

		local key = inspectAndBuyKeyMapper2(data.storeId, bundleId)
		return data.FetchingStatus[key] == retrievalStatus.Fetching or data.FetchingStatus[key] == retrievalStatus.Done
	end

	local key = inspectAndBuyKeyMapper(data.storeId, assetId)
	return data.FetchingStatus[key] == retrievalStatus.Fetching or data.FetchingStatus[key] == retrievalStatus.Done
end