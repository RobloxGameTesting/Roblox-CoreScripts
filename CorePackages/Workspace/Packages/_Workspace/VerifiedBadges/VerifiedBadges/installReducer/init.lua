local VerifiedBadges = script:FindFirstAncestor("VerifiedBadges")

local Rodux = require(VerifiedBadges.Parent.Rodux)
local dependencies = require(VerifiedBadges.dependencies)
local RoduxNetworking = dependencies.RoduxNetworking

local function installReducer()
	return Rodux.combineReducers({
		VerifiedUsers = require(script.VerifiedUsers),
		VerifiedGroups = require(script.VerifiedGroups),
		NetworkStatus = RoduxNetworking.installReducer(),
	})
end

return installReducer