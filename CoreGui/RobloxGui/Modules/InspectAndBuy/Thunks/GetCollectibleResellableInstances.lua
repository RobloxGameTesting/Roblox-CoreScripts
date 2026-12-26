local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local SetCollectibleResellableInstances = require(Package.Actions.SetCollectibleResellableInstances)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getCollectibleResellableInstances")

local function GetCollectibleResellableInstances(p, p2)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p, p2)

		return PerformFetch.Single(result, function()
			return network.getCollectibleResellableInstances(p, p2):andThen(function(p3)
				local itemInstances = p3 and p3.itemInstances
				if itemInstances then
					object:dispatch(SetCollectibleResellableInstances(p, itemInstances))
				end

				if itemInstances then
					object:dispatch(
						SendCounter(
							Constants.Counters.GetCollectibleResellableInstances
								.. Constants.CounterSuffix.RequestSucceeded
						)
					)
				else
					object:dispatch(
						SendCounter(Constants.Counters.GetCollectibleResellableInstancesRequestSucceededWithoutResult)
					)
				end
			end, function(_)
				object:dispatch(
					SendCounter(
						Constants.Counters.GetCollectibleResellableInstances .. Constants.CounterSuffix.RequestRejected
					)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(
				SendCounter(
					Constants.Counters.GetCollectibleResellableInstances .. Constants.CounterSuffix.RequestFailed
				)
			)
		end)
	end)
end

return GetCollectibleResellableInstances