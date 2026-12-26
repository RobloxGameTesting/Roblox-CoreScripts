local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local React = require(parent.React)

local CategoryPageView = require(script.Parent.CategoryPageView)
local useCategoryPageViewModel = require(script.Parent.useCategoryPageViewModel)

local function CategoryPageContainer(p)
	local categoryPageViewModel = useCategoryPageViewModel(p)
	return React.createElement(CategoryPageView, categoryPageViewModel)
end

return CategoryPageContainer