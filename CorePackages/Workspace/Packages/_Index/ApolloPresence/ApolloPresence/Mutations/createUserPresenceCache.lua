local ApolloPresence = script:FindFirstAncestor("ApolloPresence")
local parent = ApolloPresence.Parent

local ApolloLocalState = require(parent.ApolloLocalState)
local fragments = ApolloLocalState.fragments

local Cryo = require(parent.Cryo)

local Formatters = require(ApolloPresence.Formatters)

local function createUserPresenceCache(p, userId)
	local userPresenceCache = p.cache:writeFragment({
		data = Cryo.Dictionary.join(
			{ __typename = "UserPresence" },
			Formatters.formatUserPresence(userId)
		),
		fragment = fragments.userPresenceAllFields,
	})

	return userPresenceCache
end

return createUserPresenceCache