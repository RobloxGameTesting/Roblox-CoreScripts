local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local parent = PYMKCarousel.Parent

local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper
local httpRequest = require(parent.DataHydration).Friends.httpRequest

return challengeRequestWrapper(httpRequest)