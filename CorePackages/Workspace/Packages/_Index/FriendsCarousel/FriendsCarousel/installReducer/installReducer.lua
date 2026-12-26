local FriendsCarousel = script:FindFirstAncestor("FriendsCarousel")
local dependencies = require(FriendsCarousel.dependencies)

local Rodux = dependencies.Rodux
local RoduxNetworking = dependencies.RoduxNetworking

local Friends = require(script.Parent.Friends)

return function()
	return Rodux.combineReducers({
		Friends = Friends,
		NetworkStatus = RoduxNetworking.installReducer(),
	})
end