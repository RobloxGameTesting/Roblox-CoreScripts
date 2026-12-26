local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)
local SetAssets = require(Package.Actions.SetAssets)
local GetProductInfo = require(Package.Thunks.GetProductInfo)
local GetAssetBundles = require(Package.Thunks.GetAssetBundles)
local GetVersionInfo = require(Package.Thunks.GetVersionInfo)

local list = { Network }

local function BatchGetAssets(items)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local assetIds = {}
		if items then
			for _, item in items do
				table.insert(assetIds, tonumber(item.assetId))
			end
		end

		return PerformFetch.Single("BatchGetAssets", function()
			return network.getBatchItemDetails(assetIds, Enum.AvatarItemType.Asset):andThen(function(items)
				local list = {}
				for _, item in items do
					table.insert(list, { assetId = tostring(item.Id) })
				end

				for _, item in list do
					coroutine.wrap(function()
						object:dispatch(GetProductInfo(item.assetId))

						if item.parentBundleId == nil then
							object:dispatch(GetAssetBundles(item.assetId))
						end

						object:dispatch(GetVersionInfo(item.assetId))
					end)()
				end

				object:dispatch(SetAssets(list))

				object:dispatch(
					SendCounter(Constants.Counters.BatchGetAssets .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.BatchGetAssets .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(SendCounter(Constants.Counters.BatchGetAssets .. Constants.CounterSuffix.RequestFailed))
		end)
	end)
end

return BatchGetAssets