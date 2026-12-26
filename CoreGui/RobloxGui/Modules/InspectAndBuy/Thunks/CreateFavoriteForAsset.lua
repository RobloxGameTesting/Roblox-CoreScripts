local CorePackages = game:GetService("CorePackages")
local Promise = require(CorePackages.Packages.Promise)
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local Analytics = require(Package.Services.Analytics)
local SetFavoriteAsset = require(Package.Actions.SetFavoriteAsset)
local SetAssets = require(Package.Actions.SetAssets)
local AssetInfo = require(Package.Models.AssetInfo)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = {
	Network,
	Analytics,
}

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("createFavoriteForAsset")

local function CreateFavoriteForAsset(key)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local analytics = networks[Analytics]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, key)

		return PerformFetch.Single(result, function(_)
			return network.createFavoriteForAsset(key):andThen(function()
				object:dispatch(SetFavoriteAsset(key, true))
				local numFavorites = object:getState().assets[key].numFavorites
				local assetInfo = AssetInfo.fromGetAssetFavoriteCount(key, numFavorites + 1)
				object:dispatch(SetAssets({ assetInfo }))
				analytics.reportFavoriteItem("Asset", key, true, true, "", numFavorites + 1)

				object:dispatch(
					SendCounter(Constants.Counters.CreateFavoriteForAsset .. Constants.CounterSuffix.RequestSucceeded)
				)
				return Promise.resolve()
			end, function(err)
				object:dispatch(
					SendCounter(Constants.Counters.CreateFavoriteForAsset .. Constants.CounterSuffix.RequestRejected)
				)
				return Promise.reject(tostring(err.StatusMessage))
			end)
		end)(object):catch(function(err)
			local numFavorites = object:getState().assets[key].numFavorites
			analytics.reportFavoriteItem("Asset", key, true, false, err, numFavorites)
			object:dispatch(
				SendCounter(Constants.Counters.CreateFavoriteForAsset .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return CreateFavoriteForAsset