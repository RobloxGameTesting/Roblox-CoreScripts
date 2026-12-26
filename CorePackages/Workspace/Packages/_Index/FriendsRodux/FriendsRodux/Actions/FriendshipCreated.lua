local parent = script.Parent.Parent
local parent2 = parent.Parent
local Rodux = require(parent2.Rodux)
local roduxFriendsTypes = require(parent.roduxFriendsTypes)

return Rodux.makeActionCreator(script.Name, function(userId1: string, userId2: string)
	return {
		payload = {
			userId1 = userId1,
			userId2 = userId2,
		},
	}
end)