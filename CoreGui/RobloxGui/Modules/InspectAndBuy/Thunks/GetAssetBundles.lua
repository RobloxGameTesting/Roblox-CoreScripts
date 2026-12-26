local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local BundleInfo = require(Package.Models.BundleInfo)
local SetBundles = require(Package.Actions.SetBundles)
local GetProductInfo = require(Package.Thunks.GetProductInfo)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SetAssetToBundlesMapping = require(Package.Actions.SetAssetToBundlesMapping)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getAssetBundles")

local function GetAssetBundles(p)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p)

		return PerformFetch.Single(result, function(_)
			return network.getAssetBundles(p):andThen(function(p2)
				local bundleIds = {}
				local bundleInfos = {}

				for _, v in pairs(p2.data) do
					local bundleInfo = BundleInfo.fromGetAssetBundles(v)
					table.insert(bundleInfos, bundleInfo)
					table.insert(bundleIds, tostring(bundleInfo.bundleId))

					local found = false
					for _, item in pairs(v.items) do
						if item.type == "UserOutfit" then
							found = true
							break
						end
					end

					if not found then
						for _, item in pairs(v.items) do
							if not object:getState().assets[item.id] then
								coroutine.wrap(function()
									object:dispatch(GetProductInfo(item.id))
								end)()
							end
						end
					end
				end

				object:dispatch(SetBundles(bundleInfos))

				object:dispatch(SetAssetToBundlesMapping(tostring(p), bundleIds))

				object:dispatch(
					SendCounter(Constants.Counters.GetAssetBundles .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetAssetBundles .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(SendCounter(Constants.Counters.GetAssetBundles .. Constants.CounterSuffix.RequestFailed))
		end)
	end)
end

return GetAssetBundles