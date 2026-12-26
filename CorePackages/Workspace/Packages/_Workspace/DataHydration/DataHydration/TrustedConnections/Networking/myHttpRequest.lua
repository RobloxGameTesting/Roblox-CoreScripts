local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local HttpRequest = require(parent.HttpRequest)
local maxRetryCount = game:DefineFastInt("TrustedContactsHttpRetryCount", 3)

local config = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
	maxRetryCount = maxRetryCount,
})

return config