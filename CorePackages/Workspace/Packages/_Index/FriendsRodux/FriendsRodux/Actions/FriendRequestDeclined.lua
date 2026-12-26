local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(ids)
	return { ids = ids }
end)