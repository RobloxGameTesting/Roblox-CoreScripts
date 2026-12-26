local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)
local SetAvatarPreviewDetails = require(Package.Actions.SetAvatarPreviewDetails)
local AssetInfo = require(Package.Models.AssetInfo)
local BundleInfo = require(Package.Models.BundleInfo)
local SetAssets = require(Package.Actions.SetAssets)
local SetBundles = require(Package.Actions.SetBundles)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)
local AvatarExperienceFlags = require(CorePackages.Workspace.Packages.AvatarExperienceFlags)
local AvatarExperienceModel = require(CorePackages.Workspace.Packages.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local GetItemDetails = require(Package.Thunks.GetItemDetails)
local FFlagAXEnableBatchItemDetailsFetchV2 = AvatarExperienceFlags.FFlagAXEnableBatchItemDetailsFetchV2
local constants = AvatarExperienceInspectAndBuy.Constants
local BatchItemDetailsPerformFetchKey = constants.BatchItemDetailsPerformFetchKey
local FFlagAXWrapInspectAndBuyThunksInTasks = require(Package.Flags.FFlagAXWrapInspectAndBuyThunksInTasks)

local list = { Network }

local function GetAvatarPreview(items)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local list = {}
		if items then
			for _, item in items do
				table.insert(list, {
					id = item.assetId,
					meta = item.meta,
				})
			end
		end

		return PerformFetch.Single("PreviewAvatar", function()
			return network.getPreviewAvatar(list):andThen(function(p)
				object:dispatch(SetAvatarPreviewDetails(p))

				if not FFlagAXEnableBatchItemDetailsFetchV2 and p.look and p.look.items then
					for _, item in p.look.items do
						if FFlagAXWrapInspectAndBuyThunksInTasks then
							task.spawn(function()
								if item.itemType == ItemTypeEnum.Asset then
									object:dispatch(GetItemDetails(item.id, Enum.AvatarItemType.Asset))
								elseif item.itemType == ItemTypeEnum.Bundle then
									object:dispatch(GetItemDetails(item.id, Enum.AvatarItemType.Bundle))
								end
							end)
						elseif item.itemType == ItemTypeEnum.Asset then
							object:dispatch(GetItemDetails(item.id, Enum.AvatarItemType.Asset))
						elseif item.itemType == ItemTypeEnum.Bundle then
							object:dispatch(GetItemDetails(item.id, Enum.AvatarItemType.Bundle))
						end
					end
				end

				if FFlagAXEnableBatchItemDetailsFetchV2 then
					local list = {}
					if p.look and p.look.items then
						for _, item in p.look.items do
							table.insert(list, {
								itemType = if item.itemType == ItemTypeEnum.Asset
									then Enum.AvatarItemType.Asset.Value
									else Enum.AvatarItemType.Bundle.Value,
								id = tonumber(item.id) or 0,
							})
						end
					end
					PerformFetch.Single(BatchItemDetailsPerformFetchKey, function()
						return network.getBatchItemDetailsV2(list)
							:andThen(function(p)
								if FFlagAXWrapInspectAndBuyThunksInTasks and p and p.data then
									task.spawn(function()
										local assetInfos = {}
										local bundleInfos = {}
										for _, v in p.data do
											if v.itemType == ItemTypeEnum.Asset then
												table.insert(assetInfos, AssetInfo.fromGetItemDetailsV2(v))
											elseif v.itemType == ItemTypeEnum.Bundle then
												table.insert(bundleInfos, BundleInfo.fromGetItemDetailsV2(v))
											end
										end

										object:dispatch(SetAssets(assetInfos))
										object:dispatch(SetBundles(bundleInfos))
									end)
								elseif p and p.data then
									local assetInfos = {}
									local bundleInfos = {}
									for _, v in p.data do
										if v.itemType == ItemTypeEnum.Asset then
											table.insert(assetInfos, AssetInfo.fromGetItemDetailsV2(v))
										elseif v.itemType == ItemTypeEnum.Bundle then
											table.insert(bundleInfos, BundleInfo.fromGetItemDetailsV2(v))
										end
									end

									object:dispatch(SetAssets(assetInfos))
									object:dispatch(SetBundles(bundleInfos))
								end
							end, function(_)
								object:dispatch(
									SendCounter(
										Constants.Counters.BatchGetItemDetails
											.. Constants.CounterSuffix.RequestRejected
									)
								)
							end)
					end)(object)

					object:dispatch(
						SendCounter(Constants.Counters.BatchGetItemDetails .. Constants.CounterSuffix.RequestSucceeded)
					)
				end
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetAvatarPreview .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(SendCounter(Constants.Counters.GetAvatarPreview .. Constants.CounterSuffix.RequestFailed))
		end)
	end)
end

return GetAvatarPreview