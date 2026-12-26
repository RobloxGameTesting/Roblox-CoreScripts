local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local React = require(parent.React)

local SearchResultsView = require(script.Parent.SearchResultsView)
local useSearchResultsViewModel = require(script.Parent.useSearchResultsViewModel)

local function SearchResultsContainer(p)
	local searchResultsViewModel = useSearchResultsViewModel(p)
	return React.createElement(SearchResultsView, searchResultsViewModel)
end

return SearchResultsContainer