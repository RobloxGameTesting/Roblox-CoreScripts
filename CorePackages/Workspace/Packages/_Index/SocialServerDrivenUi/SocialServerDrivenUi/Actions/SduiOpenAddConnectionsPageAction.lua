local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiCoreSystem = require(parent.SduiCoreSystem)

local function SduiOpenAddConnectionsPageAction(_, _, p, _)
	local navigation = p.dependencies.getNavigation()
	navigation.navigate(AppPage.CoHubAddConnections)
end

return SduiOpenAddConnectionsPageAction