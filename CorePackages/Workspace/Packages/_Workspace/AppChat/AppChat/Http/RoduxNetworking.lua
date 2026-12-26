local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local HttpRequest = require(parent.HttpRequest)
local RoduxNetworking = require(parent.RoduxNetworking)

local Logger = require(parent.Loggers).Logger
local logger = Logger.new(Logger, "AppChat")

return RoduxNetworking.config({
	keyPath = "ChatAppReducer.networkStatus",
	networkImpl = HttpRequest.config({
		requestFunction = function(p, p2, p3)
			logger:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
		postRequestFunction = function(p, p2)
			logger:debug(
				"Returned: {}",
				string.format(
					"[ requestMethod = %q, url = %q, statusCode = %s ]",
					p2.requestMethod,
					p2.url,
					p.StatusCode
				)
			)
		end,
		maxRetryCount =
			if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("AppChatRoduxNetworkingHttpRetryCount", 4) else nil,
	}),
	killRequestWithFilteredIds = true,
})