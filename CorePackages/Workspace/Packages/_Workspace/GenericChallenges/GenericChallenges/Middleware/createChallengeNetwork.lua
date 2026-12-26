local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local HttpClient = require(parent.HttpClient)
local ChallengeNetworkWrapper = require(script.Parent.ChallengeNetworkWrapper)
local InterceptChallenge = require(script.Parent.InterceptChallenge)

return function(p, p2)
	local v = p2 or HttpClient.withRetry(HttpClient.createRequestInternalNetwork())
	return ChallengeNetworkWrapper(v, p)
end