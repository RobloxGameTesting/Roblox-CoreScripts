local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "landing-page-api/v1/build-page",
})

local function getBuildInspirationPageUrl()
	return urlBuilder()
end

return getBuildInspirationPageUrl