local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getPlayerModel")

local function GetCharacterModelFromUserId(p, userId, callback)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p, userId)

		return PerformFetch.Single(result, function()
			return network.getModelFromUserId(p):andThen(function(p)
				callback(p)
				object:dispatch(
					SendCounter(
						Constants.Counters.GetCharacterModelFromUserId .. Constants.CounterSuffix.RequestSucceeded
					)
				)
			end, function(_)
				object:dispatch(
					SendCounter(
						Constants.Counters.GetCharacterModelFromUserId .. Constants.CounterSuffix.RequestRejected
					)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(
				SendCounter(Constants.Counters.GetCharacterModelFromUserId .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return GetCharacterModelFromUserId