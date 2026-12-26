local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local React = require(parent.React)

local SearchFieldView = require(script.Parent.SearchFieldView)
local useSearchFieldViewModel = require(script.Parent.useSearchFieldViewModel)

local function SearchField(p)
	local searchFieldViewModel = useSearchFieldViewModel(p)
	return React.createElement(SearchFieldView, searchFieldViewModel)
end

return SearchField