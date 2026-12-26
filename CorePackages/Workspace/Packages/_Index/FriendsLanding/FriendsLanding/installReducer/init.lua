local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local Rodux = dependencies.Rodux
local RoduxNetworking = dependencies.RoduxNetworking

return function()
	return Rodux.combineReducers({
		Friends = require(script.Friends)(),
		NetworkStatus = RoduxNetworking.installReducer(),
	})
end