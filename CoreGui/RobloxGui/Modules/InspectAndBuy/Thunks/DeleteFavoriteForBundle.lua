local CorePackages = game:GetService("CorePackages")
local Promise = require(CorePackages.Packages.Promise)
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local Analytics = require(Package.Services.Analytics)
local SetFavoriteBundle = require(Package.Actions.SetFavoriteBundle)
local SetBundles = require(Package.Actions.SetBundles)
local BundleInfo = require(Package.Models.BundleInfo)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = {
	Network,
	Analytics,
}

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("deleteFavoriteForBundle")

local function DeleteFavoriteForBundle(key)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local analytics = networks[Analytics]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, key)

		return PerformFetch.Single(result, function()
			return network.deleteFavoriteForBundle(key):andThen(function()
				object:dispatch(SetFavoriteBundle(key, false))
				local numFavorites = object:getState().bundles[key].numFavorites

				local bundleInfo = BundleInfo.fromGetBundleFavoriteCount(key, numFavorites - 1)
				object:dispatch(SetBundles({ bundleInfo }))
				analytics.reportFavoriteItem("Bundle", key, false, true, "", numFavorites - 1)
				object:dispatch(
					SendCounter(Constants.Counters.DeleteFavoriteForBundle .. Constants.CounterSuffix.RequestSucceeded)
				)
				return Promise.resolve()
			end, function(err)
				object:dispatch(
					SendCounter(Constants.Counters.DeleteFavoriteForBundle .. Constants.CounterSuffix.RequestRejected)
				)
				return Promise.reject(tostring(err.StatusMessage))
			end)
		end)(object):catch(function(err)
			local numFavorites = object:getState().bundles[key].numFavorites
			analytics.reportFavoriteItem("Bundle", key, false, false, err, numFavorites)
			object:dispatch(
				SendCounter(Constants.Counters.DeleteFavoriteForBundle .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return DeleteFavoriteForBundle