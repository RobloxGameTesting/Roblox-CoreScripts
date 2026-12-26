local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper
local httpRequest = require(parent.DataHydration).Friends.httpRequest

return challengeRequestWrapper(httpRequest)