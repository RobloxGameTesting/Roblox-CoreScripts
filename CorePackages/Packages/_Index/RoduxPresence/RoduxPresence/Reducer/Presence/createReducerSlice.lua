local RoduxPresence = script:FindFirstAncestor("RoduxPresence")
local parent = RoduxPresence.Parent
local Cryo = require(parent.Cryo)

local getDeepValue = require(RoduxPresence.getDeepValue)

local Actions = RoduxPresence.Actions
local ReceivedUserPresence = require(Actions.ReceivedUserPresence)

return function(key, key2, p)
	local presenceNetworking = p.presenceNetworking

	local function handlePresenceModel(dict, p)
		local v = dict[key]
		local userId = tostring(p.userId)

		local deepValue = getDeepValue(dict, string.format("byUserId.%s.%s", userId, key2))
		if deepValue and v[deepValue] then
			deepValue = tostring(deepValue)
			v = Cryo.Dictionary.join(v, {
				[deepValue] = Cryo.List.removeValue(v[deepValue], userId),
			})
		end

		local list = v[p[key2]]
		if not list or not table.find(list, userId) then
			return Cryo.Dictionary.join(v, {
				[tostring(p[key2])] = Cryo.List.join(list or {}, { userId }),
			})
		end

		return v
	end

	return function(dict, data)
		assert(dict, "state should not be nil")

		if data.type == ReceivedUserPresence.name then
			return handlePresenceModel(dict, data.payload)
		elseif data.type == presenceNetworking.GetPresencesFromUserIds.Succeeded.name then
			local userPresences = data.responseBody.userPresences

			local v = dict[key]
			for _, userPresence in ipairs(userPresences) do
				v = handlePresenceModel(dict, userPresence)
			end

			return v
		end

		return dict[key]
	end
end