local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local SetAssets = require(Package.Actions.SetAssets)
local AssetInfo = require(Package.Models.AssetInfo)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getAssetFavoriteCount")

local function GetAssetFavoriteCount(p)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p)

		return PerformFetch.Single(result, function(_)
			return network.getAssetFavoriteCount(p):andThen(function(p2)
				if p2 then
					local assetInfo = AssetInfo.fromGetAssetFavoriteCount(p, p2)
					object:dispatch(SetAssets({ assetInfo }))
				end
				object:dispatch(
					SendCounter(Constants.Counters.GetAssetFavoriteCount .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetAssetFavoriteCount .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(
				SendCounter(Constants.Counters.GetAssetFavoriteCount .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return GetAssetFavoriteCount