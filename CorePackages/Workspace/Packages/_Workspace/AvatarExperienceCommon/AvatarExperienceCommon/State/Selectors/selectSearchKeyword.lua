local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen
local FFlagUseNavigationSelectors = require(parent.SharedFlags).FFlagUseNavigationSelectors
local FFlagSignalsNavP3gAvatarExperience = require(parent.SharedFlags).FFlagSignalsNavP3gAvatarExperience
local Selectors = require(parent.NavigationRodux).Selectors
local GetLegacyNavigationStore = require(parent.NavigationRodux).GetLegacyNavigationStore
local selectCurrentAvatarRoute = require(AvatarExperienceCommon.State.Selectors.selectCurrentAvatarRoute)

local function selectSearchKeyword(p)
	local route
	if FFlagSignalsNavP3gAvatarExperience then
		route = GetLegacyNavigationStore(false).getCurrentRoute(false)
	elseif FFlagUseNavigationSelectors then
		route = p.Navigation and Selectors.selectCurrentRoactNavigationRoute(p)
	else
		route = p.Navigation and p.Navigation.currentRoute
	end

	local searchKeyword = route
		and route.params
		and route.params.searchParams
		and route.params.searchParams.searchKeyword
	if searchKeyword then
		return searchKeyword
	end

	local currentAvatarRoute = selectCurrentAvatarRoute(p)
	if currentAvatarRoute and currentAvatarRoute.name == avatarScreen.CatalogSearch then
		local key = currentAvatarRoute.key
		return p.Search
			and p.Search.SearchesInCatalog
			and p.Search.SearchesInCatalog[key]
			and p.Search.SearchesInCatalog[key].keyword
	end

	return nil
end

return selectSearchKeyword