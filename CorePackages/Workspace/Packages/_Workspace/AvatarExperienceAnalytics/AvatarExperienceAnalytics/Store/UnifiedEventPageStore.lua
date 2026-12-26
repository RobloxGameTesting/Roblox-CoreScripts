local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local NavigationRodux = require(parent.NavigationRodux)
local GetLegacyNavigationStore = NavigationRodux.GetLegacyNavigationStore
local sendAXCounterV2 = require(script.Parent.Parent.sendAXCounterV2)

local currentPageProvider

local function setPageProvider(pageProvider)
	currentPageProvider = pageProvider
end

local function fallbackPageName() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return GetLegacyNavigationStore(false).getCurrentLegacyRoute(false)
	end)
	if not success or result == nil or #result == 0 then
		return nil
	end

	return result[#result].name
end

local function getPageFields()
	local currentPageProvider2 = currentPageProvider
	if currentPageProvider2 ~= nil then
		local success, result, navigationOpaquePage = pcall(currentPageProvider2)
		if not success then
			sendAXCounterV2("UnifiedEventPageResolutionFailed", { Source = "provider" })
		elseif result ~= nil then
			return {
				navigationPage = result,
				navigationOpaquePage = navigationOpaquePage or "Unknown",
			}
		end
	end
	local navigationPage = fallbackPageName() -- inferred equivalent call
	if navigationPage == nil then
		return { navigationPage = "Unknown", navigationOpaquePage = "Unknown" }
	end

	return {
		navigationPage = navigationPage,
		navigationOpaquePage = currentPageProvider2 == nil and "Unregistered" or "Unknown",
	}
end

return {
	UNKNOWN = "Unknown",
	UNREGISTERED = "Unregistered",
	setPageProvider = setPageProvider,
	getPageFields = getPageFields,
}