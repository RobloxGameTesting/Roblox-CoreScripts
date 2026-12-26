local UserRelationshipModals = script:FindFirstAncestor("UserRelationshipModals")
local parent = UserRelationshipModals.Parent

local RoduxNetworking = require(parent.RoduxNetworking)

local HttpRequest = require(parent.HttpRequest)
local maxRetryCount = game:DefineFastInt("AddFriendsHttpRetryCount", 3)

local RODUX_KEY = require(UserRelationshipModals.Rodux.RODUX_KEY)

local networkImpl = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
	maxRetryCount = maxRetryCount,
})

local config = RoduxNetworking.config({
	keyPath = `{RODUX_KEY}.NetworkStatus`,
	networkImpl = networkImpl,
})

return config