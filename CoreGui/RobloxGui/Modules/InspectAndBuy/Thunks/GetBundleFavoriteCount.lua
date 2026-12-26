local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local SetBundles = require(Package.Actions.SetBundles)
local BundleInfo = require(Package.Models.BundleInfo)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getBundleFavoriteCount")

local function GetBundleFavoriteCount(p)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p)

		return PerformFetch.Single(result, function(_)
			return network.getBundleFavoriteCount(p):andThen(function(p2)
				if p2 then
					local bundleInfo = BundleInfo.fromGetBundleFavoriteCount(p, p2)
					object:dispatch(SetBundles({ bundleInfo }))
				end
				object:dispatch(
					SendCounter(Constants.Counters.GetBundleFavoriteCount .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetBundleFavoriteCount .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(
				SendCounter(Constants.Counters.GetBundleFavoriteCount .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return GetBundleFavoriteCount