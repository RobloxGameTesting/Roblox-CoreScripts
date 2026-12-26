local Charts = script:FindFirstAncestor("Charts")
local parent = Charts.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "charts-api/v1/charts-sort-detail",
})

local function getChartsSortDetailPostUrl()
	return urlBuilder()
end

return getChartsSortDetailPostUrl