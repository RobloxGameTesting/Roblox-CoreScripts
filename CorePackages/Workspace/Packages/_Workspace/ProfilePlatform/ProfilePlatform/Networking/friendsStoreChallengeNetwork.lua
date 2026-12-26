local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper
local httpRequest = require(parent.DataHydration).Friends.httpRequest

return challengeRequestWrapper(httpRequest)