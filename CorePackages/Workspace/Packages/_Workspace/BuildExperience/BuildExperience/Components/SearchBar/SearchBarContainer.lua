local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local SearchBarView = require(script.Parent.SearchBarView)
local useSearchBarViewModel = require(script.Parent.useSearchBarViewModel)

local function SearchBarContainer(p)
	local searchBarViewModel = useSearchBarViewModel(p)
	return React.createElement(SearchBarView, searchBarViewModel)
end

return SearchBarContainer