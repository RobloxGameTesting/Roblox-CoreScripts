local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local function SduiOpenMarketplaceAction(_, _, p, _)
	local navigation = p.dependencies.getNavigation()
	navigation.navigate(AvatarScreen.Catalog)
end

return SduiOpenMarketplaceAction