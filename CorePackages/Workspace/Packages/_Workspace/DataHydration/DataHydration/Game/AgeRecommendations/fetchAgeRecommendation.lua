local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)
local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = Http.Url

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "experience-guidelines-api/experience-guidelines/get-age-recommendation",
})

local result = urlBuilder()

local function requestAgeRecommendation(universeId: string)
	local postBody = HttpService:JSONEncode({ universeId = universeId })
	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	return config(result, "POST", { postBody = postBody })
end

return requestAgeRecommendation