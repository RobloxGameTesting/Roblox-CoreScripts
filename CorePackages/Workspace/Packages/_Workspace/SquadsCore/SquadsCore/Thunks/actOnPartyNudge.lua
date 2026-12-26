local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local leaveSquad = require(script.Parent.leaveSquad)

local Constants = require(SquadsCore.Common.Constants)
local logInExpCoplayTelemetry = require(SquadsCore.Analytics.logInExpCoplayTelemetry)
local SquadCoplayJoin = require(SquadsCore.Enums.SquadCoplayJoin)
local SquadLocationEnum = require(SquadsCore.Enums.SquadLocationEnum)
local SquadPromptType = require(SquadsCore.Enums.SquadPromptType)
local NetworkingSquads = require(SquadsCore.Http.NetworkingSquads)

local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled

local function fn(
	action: string,
	nudgeId: string,
	callback,
	callback2,
	squadLocation,
	partyAttemptId: string?,
	parentChannelId: string?
) -- 2 equivalent calls inferred from this helper
	return function(object)
		local result = object:dispatch(NetworkingSquads.ActOnPartyNudge.API({
			action = action,
			nudgeId = nudgeId,
			leaveExisting = true,
			partyAttemptId = partyAttemptId,
			squadLocation = squadLocation,
			parentChannelId = parentChannelId,
		}))
		result = result:andThen(function(p)
			local flag = action == Constants.ACCEPT_START_PARTY_REQUEST_ACTION
				or action == Constants.ACCEPT_PARTY_INVITE_ACTION

			if flag then
				local groupUpId = p.responseBody.groupUp.groupUpId
				local members = p.responseBody.groupUp.members

				if groupUpId and members then
					local v
					if action == Constants.ACCEPT_START_PARTY_REQUEST_ACTION then
						v = SquadCoplayJoin.SquadNudgeCreation
					else
						v = SquadCoplayJoin.SquadNudgeJoin
					end

					logInExpCoplayTelemetry(groupUpId, members, squadLocation, v, callback2)
				end
			end
		end)

		return result:catch(function(_)
			if
				action == Constants.ACCEPT_START_PARTY_REQUEST_ACTION
				or action == Constants.ACCEPT_PARTY_INVITE_ACTION
			then
				callback(object, {
					hideCancelButton = true,
					promptType = SquadPromptType.Error,
				})
			end
		end)
	end
end

return function(
	action: string,
	nudgeId: string,
	flag: boolean,
	callback,
	callback2,
	squadLocation,
	flag2: boolean,
	partyAttemptId: string?,
	parentChannelId: string?
)
	return function(object)
		local state = object:getState()
		local squadId = state.Squad
			and state.Squad.Squad
			and state.Squad.Squad.currentSquad
			and state.Squad.Squad.currentSquad.squadId

		if not squadId or squadId == "" or not flag then
			return object:dispatch(
				fn(action, nudgeId, callback, callback2, squadLocation, partyAttemptId, parentChannelId) -- inferred equivalent call
			)
		end

		return Promise.new(function(resolve, reject)
			object:dispatch(leaveSquad(
				SquadPromptType.JoinAnotherSquad,
				callback,
				function()
					object:dispatch(
						fn(action, nudgeId, callback, callback2, squadLocation, partyAttemptId, parentChannelId) -- inferred equivalent call
					)
						:andThen(resolve)
						:catch(reject)
				end,
				squadLocation,
				not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or flag2
			))
		end)
	end
end