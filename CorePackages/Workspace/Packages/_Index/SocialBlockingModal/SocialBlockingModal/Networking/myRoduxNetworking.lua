local SocialBlockingModal = script:FindFirstAncestor("SocialBlockingModal")
local parent = SocialBlockingModal.Parent

local RoduxNetworking = require(parent.RoduxNetworking)
local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper

local HttpRequest = require(parent.HttpRequest)
local maxRetryCount = game:DefineFastInt("AddFriendsHttpRetryCount", 3)

local RODUX_KEY = require(SocialBlockingModal.Rodux.RODUX_KEY)

local config = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
	maxRetryCount = maxRetryCount,
})

local config2 = RoduxNetworking.config({
	keyPath = `{RODUX_KEY}.NetworkStatus`,
	networkImpl = challengeRequestWrapper(config),
})

return config2