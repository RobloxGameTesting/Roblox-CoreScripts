local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)

local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaHomeSubTab = SharedFlags.FFlagAppIaHomeSubTab

local function shouldShowLeftHeader(p, p2, flag)
	local isHome = p == AppPage.Home
		or p == AppPage.Games
		or FFlagAppIaHomeSubTab and p == NavigationRodux.Constants.HomeContainerName
	local isHome2 = p2 == AppPage.Home or p2 == AppPage.Games

	if not isHome and not isHome2 then
		return false
	end

	if not isHome or p2 ~= p then
		return true
	end

	local isGameDetail = isHome and p2 == AppPage.GameDetail

	return (isHome2 or isGameDetail) and not flag
end

return shouldShowLeftHeader