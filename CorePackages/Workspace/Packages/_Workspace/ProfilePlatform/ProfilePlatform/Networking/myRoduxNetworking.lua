local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local httpRequest = LuaSocialLibrariesDeps.httpRequest
local RODUX_KEY = require(ProfilePlatform.Common.Constants).RODUX_KEY
local Lumberyak = require(parent.Lumberyak)

local logger = Lumberyak.Logger.new(nil, RODUX_KEY)
local result = logger:new(RODUX_KEY .. " Networking")
local maxRetryCount = game:DefineFastInt("ProfilePlatformHttpRetryCount", 3)

local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper

local defineFastFlag = game:DefineFastFlag("EnableProfilePlatformChallengeInterceptor", false)

local FFlagProfilePlatformUseRoduxNetworkingRefactor = require(ProfilePlatform.Flags.FFlagProfilePlatformUseRoduxNetworkingRefactor)

local myRoduxNetworkingImpl = require(ProfilePlatform.Networking.myRoduxNetworkingImpl)

local config = httpRequest.config({
	requestFunction = function(p, p2, p3)
		result:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
		return httpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
	postRequestFunction = function(p, p2)
		result:debug(
			"Returned: {}",
			string.format(
				"[ requestMethod = %q, url = %q, statusCode = %s, body = %s ]",
				p2.requestMethod,
				p2.url,
				p.StatusCode,
				p.Body
			)
		)
	end,
	maxRetryCount = maxRetryCount,
})

local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking
local v = if FFlagProfilePlatformUseRoduxNetworkingRefactor then myRoduxNetworkingImpl else config
local config2 = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = defineFastFlag and challengeRequestWrapper(v) or v,
})

return config2