local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)
local Package = script.Parent.Parent
local SetBundles = require(Package.Actions.SetBundles)
local SetFavoriteBundle = require(Package.Actions.SetFavoriteBundle)
local UpdateBulkPuchaseResults = require(Package.Actions.UpdateBulkPuchaseResults)
local SetAvatarPreviewDetails = require(Package.Actions.SetAvatarPreviewDetails)
local AvatarExperienceModel = require(CorePackages.Workspace.Packages.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local FFlagAXEnableFetchAvatarPreview = require(Package.Flags.FFlagAXEnableFetchAvatarPreview)

local FFlagAXEnableInspectAndBuyBulkPurchase = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAXEnableInspectAndBuyBulkPurchase

local BundleInfo = require(Package.Models.BundleInfo)

return Rodux.createReducer(
	{},
	{
		[SetFavoriteBundle.name] = function(byId, p)
			local v = byId[p.id] or {}
			local joined = Cryo.Dictionary.join({}, v)
			byId[p.id] = Cryo.Dictionary.join(joined, BundleInfo.fromGetFavoriteForAsset(p.id, p.isFavorite))
			return byId
		end,

		[UpdateBulkPuchaseResults.name] = if FFlagAXEnableInspectAndBuyBulkPurchase
			then function(byId, p)
				local items = p.result.Items
				for _, item in items do
					if item.type == Enum.MarketplaceProductType.AvatarBundle then
						local joined = Cryo.Dictionary.join({}, byId[item.id])
						byId[item.id] = Cryo.Dictionary.join(joined, BundleInfo.fromBulkPurchaseResult(item, joined))
					end
				end
				return byId
			end
			else nil,

		[SetAvatarPreviewDetails.name] = if FFlagAXEnableFetchAvatarPreview
			then function(p, p2)
				local avatarPreviewDetails = p2.avatarPreviewDetails
				local look = avatarPreviewDetails.look
				local bundleInfosById = {}
				if look.items then
					for _, item in look.items do
						if item.itemType == ItemTypeEnum.Bundle then
							bundleInfosById[tostring(item.id)] = BundleInfo.fromAvatarPreviewItem(item)
						end
					end
				end
				return Cryo.Dictionary.join(p, bundleInfosById)
			end
			else nil,

		[SetBundles.name] = function(byBundleId, p)
			local byBundleId2 = {}

			for _, bundle in ipairs(p.bundles) do
				assert(bundle.bundleId ~= nil, "Expected a bundle id when setting a bundle's information.")
				local v = byBundleId[bundle.bundleId] or {}

				if bundle.assetsInBundle then
					local assetsInBundle = {}

					for _, v2 in bundle.assetsInBundle do
						local assetsInBundle2 = v.assetsInBundle or {}

						for _, v3 in assetsInBundle2 do
							if v3.id == v2.id then
								local joined = Cryo.Dictionary.join(v3, v2)
								table.insert(assetsInBundle, joined)
								break
							end
						end
					end
					bundle.assetsInBundle = assetsInBundle
				end

				byBundleId2[bundle.bundleId] = Cryo.Dictionary.join(v, bundle)
				if byBundleId2[bundle.bundleId] then
					byBundleId2[bundle.bundleId] = BundleInfo.getSaleDetailsForCollectibles(byBundleId2[bundle.bundleId])
				end
			end

			return Cryo.Dictionary.join(byBundleId, byBundleId2)
		end,
	}
)