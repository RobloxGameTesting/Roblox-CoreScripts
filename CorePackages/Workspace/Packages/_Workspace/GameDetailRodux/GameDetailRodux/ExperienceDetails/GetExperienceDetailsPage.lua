local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "experience-details-api/v1/get-experience-details",
	query = { universeId = "{universeId}" },
})

return function(callback, universeId)
	assert(type(universeId) == "string", "GetExperienceDetailsPage request expects universeId to be a string")
	local result = urlBuilder({ universeId = universeId })
	return callback(result, "GET")
end