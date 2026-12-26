local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local LuaSocialLibrariesDeps = require(parent3.LuaSocialLibrariesDeps)
local Lumberyak = require(parent3.Lumberyak)
local ShareLinksNetworking = require(parent3.ShareLinksNetworking)
local ShareLinksRodux = require(parent3.ShareLinksRodux)

local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking
local httpRequest = LuaSocialLibrariesDeps.httpRequest

local logger = Lumberyak.Logger.new(nil, "ShareGame")
local maxRetryCount = game:DefineFastInt("ShareGameHttpRetryCount", 3)
local result = logger:new("ShareGame Networking")
local networkImpl = httpRequest.config({
	requestFunction = function(p, p2, p3)
		result:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
		return httpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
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

local roduxNetworking = RoduxNetworking.config({
	keyPath = "NetworkStatus",
	networkImpl = networkImpl,
})

return {
	ShareLinksRodux = ShareLinksRodux.config({ keyPath = "ShareGame.ShareLinks" }),
	RoduxNetworking = roduxNetworking,
	ShareLinksNetworking = ShareLinksNetworking.config({ roduxNetworking = roduxNetworking }),
}