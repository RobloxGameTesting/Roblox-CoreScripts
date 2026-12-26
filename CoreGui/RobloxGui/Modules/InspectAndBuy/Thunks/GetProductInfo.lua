local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local AssetInfo = require(Package.Models.AssetInfo)
local SetAssets = require(Package.Actions.SetAssets)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getProductInfo")

local function GetProductInfo(player)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, player)

		return PerformFetch.Single(result, function()
			return network.getProductInfo(player):andThen(function(p)
				local assetInfo = AssetInfo.fromGetProductInfo(p)
				object:dispatch(SetAssets({ assetInfo }))
				object:dispatch(
					SendCounter(Constants.Counters.GetProductInfo .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetProductInfo .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(SendCounter(Constants.Counters.GetProductInfo .. Constants.CounterSuffix.RequestFailed))
		end)
	end)
end

return GetProductInfo