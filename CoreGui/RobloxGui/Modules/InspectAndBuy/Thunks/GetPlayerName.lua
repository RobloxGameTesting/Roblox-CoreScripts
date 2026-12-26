local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local SetPlayerName = require(Package.Actions.SetPlayerName)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getPlayerName")

local function GetPlayerName(player)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, player)

		return PerformFetch.Single(result, function()
			return network.getPlayerName(player):andThen(function(p)
				object:dispatch(SetPlayerName(p))
				object:dispatch(
					SendCounter(Constants.Counters.GetPlayerName .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(SendCounter(Constants.Counters.GetPlayerName .. Constants.CounterSuffix.RequestRejected))
			end)
		end)(object):catch(function(_)
			object:dispatch(SendCounter(Constants.Counters.GetPlayerName .. Constants.CounterSuffix.RequestFailed))
		end)
	end)
end

return GetPlayerName