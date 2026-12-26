local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local leaveSquad = require(script.Parent.leaveSquad)

local logInExpCoplayTelemetry = require(SquadsCore.Analytics.logInExpCoplayTelemetry)
local SquadCoplayJoin = require(SquadsCore.Enums.SquadCoplayJoin)
local SquadLocationEnum = require(SquadsCore.Enums.SquadLocationEnum)
local SquadPromptType = require(SquadsCore.Enums.SquadPromptType)
local NetworkingSquads = require(SquadsCore.Http.NetworkingSquads)

local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled

local function fn(squadId: string, callback, callback2, squadLocation) -- 2 equivalent calls inferred from this helper
	return function(object)
		local result = object:dispatch(NetworkingSquads.JoinSquad.API({
			squadId = squadId,
			leaveExisting = true,
			squadLocation = squadLocation,
		}))
		result = result:andThen(function(p)
			local groupUpId = p.responseBody.groupUp.groupUpId
			local members = p.responseBody.groupUp.members

			if groupUpId and members then
				logInExpCoplayTelemetry(
					groupUpId,
					members,
					squadLocation,
					SquadCoplayJoin.PartyJoin,
					callback2
				)
			end
		end)

		return result:catch(function(_)
			callback(object, {
				hideCancelButton = true,
				promptType = SquadPromptType.Error,
			})
		end)
	end
end

return function(squadId: string, callback, callback2, squadLocation, flag: boolean)
	return function(object)
		local state = object:getState()
		local currentSquadSquadId = state.Squad
			and state.Squad.Squad
			and state.Squad.Squad.currentSquad
			and state.Squad.Squad.currentSquad.squadId

		if currentSquadSquadId == squadId then
			callback(object, {
				hideCancelButton = true,
				promptType = SquadPromptType.AlreadyJoined,
			})
			return Promise.resolve({})
		end

		if not currentSquadSquadId then
			return object:dispatch(fn(squadId, callback, callback2, squadLocation)) -- inferred equivalent call
		end

		return object:dispatch(leaveSquad(
			SquadPromptType.JoinAnotherSquad,
			callback,
			function()
				object:dispatch(fn(squadId, callback, callback2, squadLocation)) -- inferred equivalent call
			end,
			squadLocation,
			not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or flag
		))
	end
end