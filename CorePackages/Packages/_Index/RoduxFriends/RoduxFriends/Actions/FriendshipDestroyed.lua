local RoduxFriends = script:FindFirstAncestor("RoduxFriends")
local parent = RoduxFriends.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(userId1, userId2)
	return {
		payload = {
			userId1 = userId1,
			userId2 = userId2,
		},
	}
end)