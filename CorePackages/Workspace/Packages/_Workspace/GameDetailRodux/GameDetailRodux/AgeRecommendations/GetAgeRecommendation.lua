local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local HttpService = game:GetService("HttpService")

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "experience-guidelines-api/experience-guidelines/get-age-recommendation",
})

return function(callback, universeId: string)
	local result = urlBuilder()
	local postBody = HttpService:JSONEncode({ universeId = universeId })
	return callback(result, "POST", { postBody = postBody })
end