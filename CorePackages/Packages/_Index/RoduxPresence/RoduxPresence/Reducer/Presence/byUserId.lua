local RoduxPresence = script:FindFirstAncestor("RoduxPresence")
local parent = RoduxPresence.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)

local Actions = RoduxPresence.Actions
local ReceivedUserPresence = require(Actions.ReceivedUserPresence)

local PresenceModel = require(RoduxPresence.Models.PresenceModel)

local v = {}
return function(p)
	local presenceNetworking = p.presenceNetworking

	return Rodux.createReducer(v, {
		[ReceivedUserPresence.name] = function(p, p2)
			local userId = p2.payload.userId
			local payload = p2.payload

			assert(PresenceModel.isValid(payload))

			return Cryo.Dictionary.join(p, { [userId] = PresenceModel.format(payload) })
		end,

		[presenceNetworking.GetPresencesFromUserIds.Succeeded.name] = function(p, p2)
			local userPresences = p2.responseBody.userPresences

			local values = {}
			for _, userPresence in ipairs(userPresences) do
				local userId = tostring(userPresence.userId)
				values[userId] = PresenceModel.format(userPresence)
			end

			return Cryo.Dictionary.join(p, values)
		end,
	})
end