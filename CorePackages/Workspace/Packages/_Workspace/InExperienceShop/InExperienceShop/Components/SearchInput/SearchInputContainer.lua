local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local React = require(parent.React)

local SearchInputView = require(script.Parent.SearchInputView)
local useSearchInputViewModel = require(script.Parent.useSearchInputViewModel)

local function SearchInputContainer(input)
	local searchInputViewModel = useSearchInputViewModel(input)
	return React.createElement(SearchInputView, searchInputViewModel)
end

return SearchInputContainer