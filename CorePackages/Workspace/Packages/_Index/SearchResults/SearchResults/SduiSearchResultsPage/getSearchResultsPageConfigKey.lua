local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage

local function getSearchResultsPageConfigKey(p: string)
	return AppPage.SearchPage .. "-" .. p
end

return getSearchResultsPageConfigKey