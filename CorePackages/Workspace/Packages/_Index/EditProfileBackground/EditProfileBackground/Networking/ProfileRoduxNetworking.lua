local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking
local httpRequest = LuaSocialLibrariesDeps.httpRequest
local Lumberyak = require(parent.Lumberyak)

local logger = Lumberyak.Logger.new(nil, "EditProfileBackground")
local result = logger:new("EditProfileBackground Networking")
local maxRetryCount = game:DefineFastInt("EditProfileBackgroundHttpRetryCount", 3)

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

local config = RoduxNetworking.config({
	keyPath = "EditProfileBackground.networkStatus",
	networkImpl = networkImpl,
})

return config