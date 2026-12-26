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

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("createFavoriteForBundle")

local function CreateFavoriteForBundle(key)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local analytics = networks[Analytics]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, key)

		return PerformFetch.Single(result, function()
			return network.createFavoriteForBundle(key):andThen(function()
				object:dispatch(SetFavoriteBundle(key, true))
				local numFavorites = object:getState().bundles[key].numFavorites

				local bundleInfo = BundleInfo.fromGetBundleFavoriteCount(key, numFavorites + 1)
				object:dispatch(SetBundles({ bundleInfo }))
				analytics.reportFavoriteItem("Bundle", key, true, true, "", numFavorites + 1)
				object:dispatch(
					SendCounter(Constants.Counters.CreateFavoriteForBundle .. Constants.CounterSuffix.RequestSucceeded)
				)
				return Promise.resolve()
			end, function(err)
				object:dispatch(
					SendCounter(Constants.Counters.CreateFavoriteForBundle .. Constants.CounterSuffix.RequestRejected)
				)
				return Promise.reject(tostring(err.StatusMessage))
			end)
		end)(object):catch(function(err)
			local numFavorites = object:getState().bundles[key].numFavorites
			analytics.reportFavoriteItem("Bundle", key, true, false, err, numFavorites)
			object:dispatch(
				SendCounter(Constants.Counters.CreateFavoriteForBundle .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return CreateFavoriteForBundle