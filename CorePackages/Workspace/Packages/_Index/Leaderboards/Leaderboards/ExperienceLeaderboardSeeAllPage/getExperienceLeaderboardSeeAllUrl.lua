local Leaderboards = script:FindFirstAncestor("Leaderboards")
local parent = Leaderboards.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url
local Constants = require(Leaderboards.ExperienceLeaderboardSeeAllPage.Constants)

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = Constants.Path,
})

local function getExperienceLeaderboardSeeAllUrl()
	return urlBuilder()
end

return getExperienceLeaderboardSeeAllUrl