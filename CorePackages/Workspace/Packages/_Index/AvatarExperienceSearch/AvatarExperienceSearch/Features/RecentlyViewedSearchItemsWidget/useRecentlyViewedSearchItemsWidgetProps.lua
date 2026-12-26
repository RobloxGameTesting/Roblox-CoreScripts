local HttpService = game:GetService("HttpService")

local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")

local parent = AvatarExperienceSearch.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local AXCommon = require(parent.AXCommon)
local PerformFetch = require(parent.Http).PerformFetch
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen
local IxpUtils = require(parent.IxpUtils)

local useNavigation = require(parent.Navigation).useNavigation
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local SearchLandingPageWidgetEnum = require(AvatarExperienceSearch.Enums.SearchLandingPageWidgetEnum)
local Counter = require(AvatarExperienceSearch.Enums.Counter)

local RecentlyViewedSearchItemsAppStorage = require(AvatarExperienceSearch.Utils.RecentlyViewedSearchItemsAppStorage)
local findItemInTryOnItems = AXCommon.Utils.findItemInTryOnItems

local GetFIntAXMaxRecentlyViewedSearchItemsInCarousel = require(AvatarExperienceSearch.Flags.GetFIntAXMaxRecentlyViewedSearchItemsInCarousel)
local AXRecentlyViewedSearchItemsIXPTest = AXCommon.Experiments.AXRecentlyViewedSearchItemsIXPTest

local function fn(p)
	return p.AvatarExperience.AvatarScene.OutfitTryOn.TryOnItems
end

local function fn2(p)
	return p.AvatarExperience.Common
end

local function fn3(p, id: string): boolean -- 1 equivalent call inferred from this helper
	return id and findItemInTryOnItems(p, id) ~= nil
end

local function fn4(p, id, kind: string) -- 1 equivalent call inferred from this helper
	local info
	if kind == "Asset" then
		info = p.AssetInfos[id]
	elseif kind == "Bundle" then
		info = p.BundleInfos[id]
	end

	if info then
		info = table.clone(info)
	end
	return info
end

local function fn5(p)
	local contextWidgetInfo = p.AvatarExperience.Common.Widgets.ContextWidgetInfo[SearchLandingPageWidgetEnum.RecentlyViewedItems]
	if
		contextWidgetInfo
		and contextWidgetInfo.Details
		and contextWidgetInfo.Details[SearchLandingPageWidgetEnum.RecentlyViewedItems]
	then
		return contextWidgetInfo.Details[SearchLandingPageWidgetEnum.RecentlyViewedItems].content
	end
	return {}
end

local function useRecentlyViewedSearchItemsWidgetProps(data)
	local ref = React.useRef(HttpService:GenerateGUID(true))
	local navigation = useNavigation()

	local fetchStatus = useSelector(function(p)
		return PerformFetch.GetStatus(p, ref.current)
	end)
	local result = useSelector(fn2)
	local result2 = useSelector(fn)

	local result3 = useSelector(fn5)

	local result4 = React.useMemo(function()
		return {
			isPositionTopVariant = IxpUtils.readTestVariable(AXRecentlyViewedSearchItemsIXPTest.EnabledTopVariant)
				or false,

			isGlobalSaveVariant = IxpUtils.readTestVariable(AXRecentlyViewedSearchItemsIXPTest.EnabledSaveInCatalog)
				or false,
		}
	end, {})

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if data.catalogAnalytics and result4 and not ref2.current then
			data.catalogAnalytics.sendAXCounterV2(Counter.RecentlyViewedEligibleUserEntered, {
				isPositionTopVariant = tostring(result4.isPositionTopVariant),
				isGlobalSaveVariant = tostring(result4.isGlobalSaveVariant),
			})
			ref2.current = true
		end
	end, { result4 })

	React.useEffect(function()
		local items = RecentlyViewedSearchItemsAppStorage.getItems()
		if #items > 0 and fetchStatus == retrievalStatus.NotStarted and data.fetchSearchRecentlyViewed then
			data.fetchSearchRecentlyViewed(ref.current, items)
		end
	end, { fetchStatus, result, data.fetchSearchRecentlyViewed })

	local callback = React.useCallback(function(p, position)
		if data.catalogAnalytics then
			data.catalogAnalytics.sendAXCounterV2(Counter.RecentlyViewedCarouselItemSelected, {
				position = tostring(position),
				itemType = p.itemType,

				isPositionTopVariant = tostring(result4.isPositionTopVariant),
				isGlobalSaveVariant = tostring(result4.isGlobalSaveVariant),
			})
		end
	end, { data.catalogAnalytics, result4 })

	local callback2 = React.useCallback(function(p, p2)
		return function()
			callback(p, p2)
			if data.toggleTryOn and not fn3(result2, p.id) then -- inferred equivalent call
				data.toggleTryOn(p)
			end
			navigation.navigate(avatarScreen.SearchLandingFocusedWidgetPage, {
				widgetType = SearchLandingPageWidgetEnum.RecentlyViewedItems,
			})
		end
	end, { navigation, data.toggleTryOn, result2, callback })

	local items = React.useMemo(function()
		local infos = {}
		for k, v in result3 do
			if #infos >= GetFIntAXMaxRecentlyViewedSearchItemsInCarousel() then
				break
			end
			local info = fn4(result, v.id, v.type) -- inferred equivalent call
			if info then
				info.itemType = v.type
				info.onActivated = callback2(info, k)
				table.insert(infos, info)
			end
		end
		return infos
	end, { result, callback2, result3 })

	React.useEffect(function()
		if items and #items > 0 then
			IxpUtils.logExperimentExposure(AXRecentlyViewedSearchItemsIXPTest)
		end
	end, { items })

	return {
		items = items,
		fetchStatus = fetchStatus,
	}
end

return useRecentlyViewedSearchItemsWidgetProps