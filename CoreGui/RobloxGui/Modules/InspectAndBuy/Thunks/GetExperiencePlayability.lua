local CorePackages = game:GetService("CorePackages")

local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch

local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local ExperienceInfo = require(Package.Models.ExperienceInfo)
local SetExperienceInfo = require(Package.Actions.SetExperienceInfo)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getExperiencePlayabilityStatus")

local function GetExperiencePlayability(p: string)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p)

		return PerformFetch.Single(result, function()
			return network.getExperiencePlayability(p):andThen(function(list)
				local item = list[1]
				local experienceInfo = ExperienceInfo.fromGetPlayabilityStatus(item)

				object:dispatch(SetExperienceInfo(experienceInfo))
				object:dispatch(
					SendCounter(Constants.Counters.GetExperiencePlayability .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetExperiencePlayability .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(
				SendCounter(Constants.Counters.GetExperiencePlayability .. Constants.CounterSuffix.RequestFailed)
			)
		end)
	end)
end

return GetExperiencePlayability