local RoduxFriends = script:FindFirstAncestor("RoduxFriends")
local parent = RoduxFriends.Parent
local llama = require(parent.llama)

return function(options, p)
	return llama.List.removeValue(options or {}, p)
end