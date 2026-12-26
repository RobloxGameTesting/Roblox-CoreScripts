local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local Friends = {
	id = AppPage.SocialTabsFriends,
	tabLabelKey = "CommonUI.Features.Label.Friends",
	getScreen = function()
		return require(SocialTabsPage.Components.TabContent.FriendsTabContent)
	end,
}

local Mutuals = {
	id = AppPage.SocialTabsMutuals,
	tabLabelKey = "Feature.Friends.Mutuals",
	getScreen = function()
		return require(SocialTabsPage.Components.TabContent.MutualsTabContent)
	end,
}

return {
	Friends = Friends,
	Mutuals = Mutuals,
	routeOrder = { Friends, Mutuals },
}