local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local Url = require(parent.Http).Url
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local AddSystemInfoToArgs = require(parent.DiscoveryUtils).AddSystemInfoToArgs

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "search-api/v1/search-results-page-stream",
})

local function getSearchResultsPageUrl(searchQuery: string, sessionId: string, globalSessionId: string)
	local v = {
		searchQuery = searchQuery,
		sessionId = sessionId,
		globalSessionId = globalSessionId,
	}
	AddSystemInfoToArgs(v)

	return UrlBuilder.addQueryString(urlBuilder(), v)
end

return getSearchResultsPageUrl