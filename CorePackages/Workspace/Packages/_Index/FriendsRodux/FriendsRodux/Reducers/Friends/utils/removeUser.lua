local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local llama = require(parent.llama)

return function(options, p)
	return llama.List.removeValue(options or {}, p)
end