local ApolloPresence = script:FindFirstAncestor("ApolloPresence")
local parent = ApolloPresence.Parent

local ApolloLocalState = require(parent.ApolloLocalState)
local fragments = ApolloLocalState.fragments

local Formatters = require(ApolloPresence.Formatters)

local function updateUserPresenceCache(p, userId)
	local result = p.cache:writeFragment({
		id = p.cache:identify({
			__typename = "UserPresence",
			id = userId.id,
		}),
		fragment = fragments.userPresenceAllFields,
		data = Formatters.formatUserPresence(userId),
	})
	return result
end

return updateUserPresenceCache