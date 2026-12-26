local parent = script.Parent
local parent2 = parent.Parent

local HttpRequest = require(parent2.HttpRequest)

local maxRetryCount = game:DefineFastInt("GameInviteHttpRetryCount", 0)

local networkImpl = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
	maxRetryCount = maxRetryCount,
})

return { networkImpl = networkImpl }