local SocialExperienceJoin = script:FindFirstAncestor("SocialExperienceJoin")
local parent = SocialExperienceJoin.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local httpRequest = LuaSocialLibrariesDeps.httpRequest
local RODUX_KEY = require(SocialExperienceJoin.Common.Constants).RODUX_KEY
local Lumberyak = require(parent.Lumberyak)

local logger = Lumberyak.Logger.new(nil, RODUX_KEY)
local result = logger:new(RODUX_KEY .. " Networking")
local maxRetryCount = game:DefineFastInt("SocialExperienceJoinHttpRetryCount", 3)

local networkImpl = httpRequest.config({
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

local config = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = networkImpl,
})

return config