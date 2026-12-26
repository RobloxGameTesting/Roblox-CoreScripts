local NavigationRodux = script:FindFirstAncestor("NavigationRodux")

local Navigation = require(NavigationRodux.Parent.Navigation)

local types = require(NavigationRodux.types)

local function selectNavigationState(p) -- 4 equivalent calls inferred from this helper
	return p.Navigation
end

local function selectCurrentRoactNavigationRoute(p)
	return selectNavigationState(p).currentRoute -- inferred equivalent call
end

local function selectLegacyHistory(p) -- 1 equivalent call inferred from this helper
	return selectNavigationState(p).history -- inferred equivalent call
end

local function selectCurrentLegacyRoute(p) -- 1 equivalent call inferred from this helper
	local legacyHistory = selectLegacyHistory(p) -- inferred equivalent call
	return legacyHistory[#legacyHistory]
end

local function selectCurrentLegacyPage(p) -- 1 equivalent call inferred from this helper
	local currentLegacyRoute = selectCurrentLegacyRoute(p) -- inferred equivalent call
	return currentLegacyRoute[#currentLegacyRoute]
end

local function selectNavigationLocked(p)
	return selectNavigationState(p).lockNavigationActions -- inferred equivalent call
end

local function selectBackNavigationDisableCounter(p)
	return selectNavigationState(p).backNavigationDisableCounter -- inferred equivalent call
end

local function selectCurrentPageName(p)
	return selectCurrentLegacyPage(p).name -- inferred equivalent call
end

return {
	selectCurrentRoactNavigationRoute = selectCurrentRoactNavigationRoute,
	selectLegacyHistory = selectLegacyHistory,
	selectNavigationLocked = selectNavigationLocked,
	selectBackNavigationDisableCounter = selectBackNavigationDisableCounter,
	selectCurrentPageName = selectCurrentPageName,
	selectCurrentLegacyRoute = selectCurrentLegacyRoute,
	selectCurrentLegacyPage = selectCurrentLegacyPage,
}