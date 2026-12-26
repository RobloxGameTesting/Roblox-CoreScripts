local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local RODUX_KEY = require(UserSearch.Common.Constants).RODUX_KEY
local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking

local myHttpRequest = require(script.Parent.myHttpRequest)
local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper
local defineFastFlag = game:DefineFastFlag("EnableUserSearchChallengeInterceptor", false)

local config = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = if defineFastFlag then challengeRequestWrapper(myHttpRequest) else myHttpRequest,
})

return config