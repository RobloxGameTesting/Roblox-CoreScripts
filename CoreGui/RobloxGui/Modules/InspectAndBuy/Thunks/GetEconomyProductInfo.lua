local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local AssetInfo = require(Package.Models.AssetInfo)
local BundleInfo = require(Package.Models.BundleInfo)
local Network = require(Package.Services.Network)
local SetAssets = require(Package.Actions.SetAssets)
local SetBundles = require(Package.Actions.SetBundles)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getEconomyProductInfo")

local function GetEconomyProductInfo(player, flag, direction)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, player)

		return PerformFetch.Single(result, function()
			return network.getEconomyProductInfo(player):andThen(function(data)
				local isAlreadyOwned = not data.purchasable and data.reason == "AlreadyOwned"
				local price = data.price or 0
				local purchasable = data.purchasable
				local premiumPricing = data.premiumPricing

				if not data.purchasable and data.reason == "InsufficientFunds" then
					purchasable = true
				end

				if flag then
					local bundleInfo = BundleInfo.fromGetEconomyProductInfo(
						isAlreadyOwned,
						direction,
						price,
						purchasable
					)
					object:dispatch(SetBundles({ bundleInfo }))
				else
					local assetInfo = AssetInfo.fromGetEconomyProductInfo(
						data,
						isAlreadyOwned,
						price,
						purchasable,
						premiumPricing
					)
					object:dispatch(SetAssets({ assetInfo }))
				end

				object:dispatch(
					SendCounter(Constants.Counters.GetEconomyProductInfo .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetEconomyProductInfo .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(
				SendCounter(Constants.Counters.GetEconomyProductInfo .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return GetEconomyProductInfo