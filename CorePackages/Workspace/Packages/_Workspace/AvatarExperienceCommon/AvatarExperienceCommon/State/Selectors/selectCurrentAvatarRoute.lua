local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local FFlagUseNavigationSelectors = require(parent.SharedFlags).FFlagUseNavigationSelectors
local FFlagSignalsNavP3gAvatarExperience = require(parent.SharedFlags).FFlagSignalsNavP3gAvatarExperience
local Selectors = require(parent.NavigationRodux).Selectors
local GetLegacyNavigationStore = require(parent.NavigationRodux).GetLegacyNavigationStore

local function selectCurrentAvatarRoute(p)
	local route
	if FFlagSignalsNavP3gAvatarExperience then
		route = GetLegacyNavigationStore(false).getCurrentRoute(false)
	elseif FFlagUseNavigationSelectors then
		route = p.Navigation and Selectors.selectCurrentRoactNavigationRoute(p)
	else
		route = p.Navigation and p.Navigation.currentRoute
	end
	local fromAvatarRoute = route and route.params and route.params.fromAvatarRoute
	return fromAvatarRoute and fromAvatarRoute.current
end

return selectCurrentAvatarRoute