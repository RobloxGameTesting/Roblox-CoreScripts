local UserRelationshipModals = script:FindFirstAncestor("UserRelationshipModals")
local parent = UserRelationshipModals.Parent

local Rodux = require(parent.Rodux)
local myRoduxNetworking = require(UserRelationshipModals.Networking.myRoduxNetworking)

local function installReducer()
	return Rodux.combineReducers({
		NetworkStatus = myRoduxNetworking.installReducer(),
	})
end

return installReducer