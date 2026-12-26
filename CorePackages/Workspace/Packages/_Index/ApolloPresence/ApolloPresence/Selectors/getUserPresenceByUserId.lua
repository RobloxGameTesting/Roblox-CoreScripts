local ApolloPresence = script:FindFirstAncestor("ApolloPresence")
local parent = ApolloPresence.Parent

local ApolloLocalState = require(parent.ApolloLocalState)
local fragments = ApolloLocalState.fragments

local function getUserPresenceByUserId(p, userId)
	local fragment = p.cache:readFragment({
		id = p.cache:identify({
			__typename = "UserPresence",
			id = userId.userId,
		}),
		fragment = fragments.userPresenceAllFields,
	})
	return fragment
end

return getUserPresenceByUserId