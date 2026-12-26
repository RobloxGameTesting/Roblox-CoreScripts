local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url
local HomeConstants = require(Home.HomeConstants)

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = HomeConstants.ApiName,
})

local function getHomePageUrl()
	return urlBuilder()
end

return getHomePageUrl