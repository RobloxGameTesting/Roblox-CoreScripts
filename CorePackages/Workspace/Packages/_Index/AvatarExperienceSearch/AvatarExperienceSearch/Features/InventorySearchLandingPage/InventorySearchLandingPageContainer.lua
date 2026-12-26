local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)

local InventorySearchLandingPageView = require(script.Parent.InventorySearchLandingPageView)
local useInventorySearchLandingPageViewModel = require(script.Parent.useInventorySearchLandingPageViewModel)

local function InventorySearchLandingPageContainer(p)
	local inventorySearchLandingPageViewModel = useInventorySearchLandingPageViewModel(p)
	return React.createElement(InventorySearchLandingPageView, inventorySearchLandingPageViewModel)
end

return InventorySearchLandingPageContainer