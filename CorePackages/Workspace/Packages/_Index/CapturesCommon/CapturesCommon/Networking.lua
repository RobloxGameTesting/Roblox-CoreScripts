local parent = script.Parent
local parent2 = parent.Parent

local LuaSocialLibrariesDeps = require(parent2.LuaSocialLibrariesDeps)

local ContentSharingNetworking = require(parent2.ContentSharingNetworking)
local httpRequest = LuaSocialLibrariesDeps.httpRequest
local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking

local config = httpRequest.config({
	requestFunction = function(p, p2, p3)
		return httpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,

	postRequestFunction = function(_, _) end,

	maxRetryCount = game:DefineFastInt("CapturesCommonMaxHttpRequestRetries", 2),
	maxWaitTime = game:DefineFastInt("CapturesCommonMaxHttpRequestWaitTime", 8),
})

local roduxNetworking = RoduxNetworking.config({
	keyPath = "NetworkStatus",
	networkImpl = config,
})

return {
	CapturesCommonNetworkImpl = config,
	CapturesCommonNetworking = ContentSharingNetworking.config({ roduxNetworking = roduxNetworking }),
}