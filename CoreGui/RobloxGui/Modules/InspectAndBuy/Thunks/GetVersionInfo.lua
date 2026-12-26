local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local AssetInfo = require(Package.Models.AssetInfo)
local SetAssets = require(Package.Actions.SetAssets)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local GetExperiencePlayability = require(Package.Thunks.GetExperiencePlayability)
local GetExperienceInfo = require(Package.Thunks.GetExperienceInfo)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getVersionInfo")

local function GetVersionInfo(p)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p)

		return PerformFetch.Single(result, function()
			return network.getVersionInfo(p):andThen(function(p2)
				local entry = p2.data[1]
				local creatingUniverseId = if entry then entry.creatingUniverseId else nil
				if creatingUniverseId then
					creatingUniverseId = tostring(creatingUniverseId)

					local assetInfo = AssetInfo.fromGetVersionInfo(p, entry)

					object:dispatch(SetAssets({ assetInfo }))

					object:dispatch(GetExperiencePlayability(creatingUniverseId))

					object:dispatch(GetExperienceInfo(creatingUniverseId))
				end
				object:dispatch(
					SendCounter(Constants.Counters.GetVersionInfo .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetVersionInfo .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(SendCounter(Constants.Counters.GetVersionInfo .. Constants.CounterSuffix.RequestFailed))
		end)
	end)
end

return GetVersionInfo