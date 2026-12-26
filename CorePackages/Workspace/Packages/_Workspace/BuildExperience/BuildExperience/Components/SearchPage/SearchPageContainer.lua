local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local SearchPageView = require(script.Parent.SearchPageView)
local useSearchPageViewModel = require(script.Parent.useSearchPageViewModel)

local function SearchPageContainer(a, b)
	local searchPageViewModel = useSearchPageViewModel(a, b)
	return React.createElement(SearchPageView, searchPageViewModel)
end

return React.forwardRef(SearchPageContainer)