local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local llama = require(parent.llama)

return function(p, p2)
	if not p then
		return { p2 }
	end

	if not llama.List.find(p, p2) then
		return llama.List.join(p, { p2 })
	end

	return p
end