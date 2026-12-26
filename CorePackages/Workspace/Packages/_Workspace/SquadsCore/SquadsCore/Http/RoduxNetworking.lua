local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local HttpRequest = require(parent.HttpRequest)
local RoduxNetworking = require(parent.RoduxNetworking)

local Logger = require(parent.Loggers).Logger
local logger = Logger.new(Logger, "SquadsCore")

local maxRetryCount = game:DefineFastInt("SquadHttpRetryCount", 3)

return RoduxNetworking.config({
	keyPath = "Squad.NetworkStatus",
	networkImpl = HttpRequest.config({
		requestFunction = function(p, p2, p3)
			logger:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
			return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end,
		postRequestFunction = function(p, p2)
			logger:debug(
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
	}),
})