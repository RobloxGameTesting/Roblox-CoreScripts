local Badges = script:FindFirstAncestor("Badges")
local parent = Badges.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "landing-page-api/badge-details-page/v1beta1",
})

local function getBadgeDetailsPostUrl()
	return urlBuilder()
end

return getBadgeDetailsPostUrl