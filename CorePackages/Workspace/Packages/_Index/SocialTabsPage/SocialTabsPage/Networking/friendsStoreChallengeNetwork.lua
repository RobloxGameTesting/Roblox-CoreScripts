local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper
local httpRequest = require(parent.DataHydration).Friends.httpRequest

return challengeRequestWrapper(httpRequest)