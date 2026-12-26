local CorePackages = game:GetService("CorePackages")
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)
local AssetInfo = require(Package.Models.AssetInfo)
local SetAssets = require(Package.Actions.SetAssets)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)

local list = { Network }

local function GetPlusExclusiveItemDetails(items)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local list = {}
		for _, item in items do
			table.insert(list, { itemType = Enum.AvatarItemType.Asset.Value, id = tonumber(item) or 0 })
		end

		return network.getBatchItemDetailsV2(list):andThen(function(p)
			if p and p.data then
				local assetInfos = {}
				for _, v in p.data do
					table.insert(assetInfos, AssetInfo.fromGetItemDetailsV2(v))
				end
				object:dispatch(SetAssets(assetInfos))
			end
			object:dispatch(
				SendCounter(Constants.Counters.BatchGetItemDetails .. Constants.CounterSuffix.RequestSucceeded)
			)
		end, function()
			object:dispatch(
				SendCounter(Constants.Counters.BatchGetItemDetails .. Constants.CounterSuffix.RequestRejected)
			)
		end)
	end)
end

return GetPlusExclusiveItemDetails