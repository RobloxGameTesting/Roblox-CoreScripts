local VerifiedBadges = script:FindFirstAncestor("VerifiedBadges")
local parent = VerifiedBadges.Parent

local UsersNetworking = require(parent.UsersNetworking)

local RoduxNetworking = require(parent.RoduxNetworking)
local HttpRequest = require(parent.HttpRequest)

local roduxNetworking = RoduxNetworking.config({
	keyPath = "VerifiedBadges.NetworkStatus",
	networkImpl = HttpRequest.config({
		requestFunction = HttpRequest.requestFunctions.RequestInternal,
		maxRetryCount = 0,
	}),
})

return {
	RoduxNetworking = roduxNetworking,
	FriendsNetworking = require(parent.FriendsNetworking).config({
		roduxNetworking = roduxNetworking,
	}),
	UsersNetworking = UsersNetworking.config({ roduxNetworking = roduxNetworking }),
}