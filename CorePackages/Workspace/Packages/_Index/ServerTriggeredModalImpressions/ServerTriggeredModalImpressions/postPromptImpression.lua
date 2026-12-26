local HttpService = game:GetService("HttpService")

local ServerTriggeredModalImpressions = script:FindFirstAncestor("ServerTriggeredModalImpressions")
local parent = ServerTriggeredModalImpressions.Parent

local Promise = require(parent.Promise)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "modals-api/v1/prompts/impression",
})

return function(callback, promptType: string, promptId: string?)
	local success, result = pcall(function()
		return callback(urlBuilder(), "POST", {
			postBody = HttpService:JSONEncode({
				promptType = promptType,
				promptId = promptId,
			}),
		})
	end)

	if not success then
		return Promise.reject(result)
	end

	return result
end