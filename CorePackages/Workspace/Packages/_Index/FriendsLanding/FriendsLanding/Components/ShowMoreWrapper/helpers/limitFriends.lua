local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local llama = dependencies.llama
local t = dependencies.t

return function(p, value)
	assert(t.table(value))
	assert(t.number(p))

	return llama.List.filter(value, function(_, p2)
		return p2 <= p
	end)
end