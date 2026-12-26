local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)
local Package = script.Parent.Parent
local AssetInfo = require(Package.Models.AssetInfo)
local SetAssets = require(Package.Actions.SetAssets)
local SetBundlesAssetIsPartOf = require(Package.Actions.SetBundlesAssetIsPartOf)
local SetAssetFromBundleInfo = require(Package.Actions.SetAssetFromBundleInfo)
local SetAvatarPreviewDetails = require(Package.Actions.SetAvatarPreviewDetails)
local SetFavoriteAsset = require(Package.Actions.SetFavoriteAsset)
local UpdateBulkPuchaseResults = require(Package.Actions.UpdateBulkPuchaseResults)
local AvatarExperienceModel = require(CorePackages.Workspace.Packages.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local FFlagAXEnableFetchAvatarPreview = require(Package.Flags.FFlagAXEnableFetchAvatarPreview)

local FFlagAXEnableInspectAndBuyBulkPurchase = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAXEnableInspectAndBuyBulkPurchase

return Rodux.createReducer({}, {
	[SetFavoriteAsset.name] = function(byId, p)
		local v = byId[p.id] or {}
		local joined = Cryo.Dictionary.join({}, v)
		byId[p.id] = Cryo.Dictionary.join(joined, AssetInfo.fromGetFavoriteForAsset(p.id, p.isFavorite))
		return byId
	end,

	[UpdateBulkPuchaseResults.name] = if FFlagAXEnableInspectAndBuyBulkPurchase
		then function(byId, p)
			local items = p.result.Items
			for _, item in items do
				if item.type == Enum.MarketplaceProductType.AvatarAsset then
					local joined = Cryo.Dictionary.join({}, byId[item.id])
					byId[item.id] = Cryo.Dictionary.join(joined, AssetInfo.fromBulkPurchaseResult(item, joined))
				end
			end
			return byId
		end
		else nil,

	[SetAssets.name] = function(byAssetId, p)
		local v = {}

		for _, asset in ipairs(p.assets) do
			assert(asset.assetId ~= nil, "Expected an asset id when setting an asset's information.")
			local v2 = byAssetId[asset.assetId] or {}
			v[asset.assetId] = Cryo.Dictionary.join(v2, asset)
			if v[asset.assetId] then
				v[asset.assetId] = AssetInfo.getSaleDetailsForCollectibles(v[asset.assetId])
			end
		end

		v = Cryo.Dictionary.join(byAssetId, v)

		return v
	end,

	[SetAvatarPreviewDetails.name] = if FFlagAXEnableFetchAvatarPreview
		then function(p, p2)
			local avatarPreviewDetails = p2.avatarPreviewDetails
			local look = avatarPreviewDetails.look
			if look.items then
				local assetInfosById = {}
				for _, item in look.items do
					if item.itemType == ItemTypeEnum.Asset then
						assetInfosById[tostring(item.id)] = AssetInfo.fromAvatarPreviewItem(item)
					end
				end
				return Cryo.Dictionary.join(p, assetInfosById)
			end
			return p
		end
		else nil,

	[SetBundlesAssetIsPartOf.name] = function(byAssetId, p)
		local assetId = tostring(p.assetId)
		local bundleIds = p.bundleIds
		local v = byAssetId[assetId] or {}
		local assetInfo = AssetInfo.fromGetAssetBundles(assetId, bundleIds)
		assetInfo = Cryo.Dictionary.join(v, assetInfo)
		return Cryo.Dictionary.join(byAssetId, { [assetId] = assetInfo })
	end,

	[SetAssetFromBundleInfo.name] = function(byAssetId, p)
		local bundleInfo = p.bundleInfo
		local assetId = tostring(p.assetId)
		local v = byAssetId[assetId] or {}
		local assetInfo = AssetInfo.fromBundleInfo(assetId, bundleInfo)
		assetInfo = Cryo.Dictionary.join(v, assetInfo)

		return Cryo.Dictionary.join(byAssetId, { [assetId] = assetInfo })
	end,
})