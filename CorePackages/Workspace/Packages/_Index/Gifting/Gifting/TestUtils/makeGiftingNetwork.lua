local HttpService = game:GetService("HttpService")

local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local HttpClient = require(parent.HttpClient)

local function makeGiftingNetwork(options)
	local response = options or {}
	local lastRequest
	local count = 0

	local mockNetwork = HttpClient.createMockNetwork({
		fallback = function(p)
			lastRequest = p
			count += 1
			local responseBody

			if response.statusCode ~= nil then
				responseBody = {
					statusCode = response.statusCode,
					responseBody = HttpService:JSONEncode(response.responseBody or {}),
				}
			else
				responseBody = response.responseBody or {}
			end

			return responseBody
		end,
	})

	return {
		network = mockNetwork,
		getLastRequest = function()
			return lastRequest
		end,
		getLastBody = function()
			local currentRequest = lastRequest
			if currentRequest == nil or currentRequest.body == nil then
				return nil
			end
			return HttpService:JSONDecode(currentRequest.body)
		end,
		getRequestCount = function()
			return count
		end,
	}
end

return makeGiftingNetwork