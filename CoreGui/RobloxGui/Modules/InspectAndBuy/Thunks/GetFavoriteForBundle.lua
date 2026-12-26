local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local SetFavoriteBundle = require(Package.Actions.SetFavoriteBundle)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getFavoriteForBundle")

local function GetFavoriteForBundle(p)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p)

		return PerformFetch.Single(result, function(_)
			return network.getFavoriteForBundle(p):andThen(function(kind)
				if kind == "null" then
					object:dispatch(SetFavoriteBundle(tostring(p), false))
				else
					object:dispatch(SetFavoriteBundle(tostring(p), true))
				end
				object:dispatch(
					SendCounter(Constants.Counters.GetFavoriteForBundle .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetFavoriteForBundle .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(
				SendCounter(Constants.Counters.GetFavoriteForBundle .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return GetFavoriteForBundle