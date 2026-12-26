local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent
local HttpRequest = require(parent.HttpRequest)
local RoduxNetworking = require(parent.RoduxNetworking)
local RODUX_KEY = require(UserList.Common.Constants).RODUX_KEY
local Lumberyak = require(parent.Lumberyak)

local logger = Lumberyak.Logger.new(nil, RODUX_KEY)
local result = logger:new(RODUX_KEY .. " Networking")

local config = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = HttpRequest.config({
		requestFunction = function(p, p2, p3)
			result:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
			return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end,
		postRequestFunction = function(p, p2)
			result:debug(
				"Returned: {}",
				string.format(
					"[ requestMethod = %q, url = %q, statusCode = %s ]",
					p2.requestMethod,
					p2.url,
					p.StatusCode
				)
			)
		end,
	}),
})

return config