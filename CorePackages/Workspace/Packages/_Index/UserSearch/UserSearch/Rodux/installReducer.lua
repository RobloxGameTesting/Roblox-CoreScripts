local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local Rodux = require(parent.Rodux)
local Presence = require(UserSearch.Rodux.Presence)
local Friends = require(UserSearch.Rodux.Friends)
local myRoduxNetworking = require(UserSearch.Networking.myRoduxNetworking)

local FFlagUserSearchPresenceStoreMigration = require(UserSearch.Flags.FFlagUserSearchPresenceStoreMigration)

return function()
	return Rodux.combineReducers({
		Presence = if FFlagUserSearchPresenceStoreMigration then nil else Presence,
		NetworkStatus = myRoduxNetworking.installReducer(),
		Friends = Friends,
	})
end