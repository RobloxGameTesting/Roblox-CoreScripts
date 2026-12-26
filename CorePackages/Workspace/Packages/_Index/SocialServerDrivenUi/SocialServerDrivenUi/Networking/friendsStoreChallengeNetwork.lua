local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper
local httpRequest = require(parent.DataHydration).Friends.httpRequest

return challengeRequestWrapper(httpRequest)