local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local CollectionService = game:GetService("CollectionService")
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)
local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)

local AvatarExperienceScreenSizeImpressionsDetector = require(script.Parent.AvatarExperienceScreenSizeImpressionsDetector)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties
local sendUnifiedEventLogForInstance = require(script.Parent.sendUnifiedEventLogForInstance)
local SeenImpressionsStore = require(script.Parent.Store.SeenImpressionsStore)

local UnifiedImpressions = SeenImpressionsStore.Category.UnifiedImpressions
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local useSelectorSignal = AvatarExperienceCommon.Hooks.useSelectorSignal
local selectSearchKeyword = AvatarExperienceCommon.State.Selectors.selectSearchKeyword

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXItemDetailsIxpExposure = AvatarExperienceFlags.FFlagAXItemDetailsIxpExposure
local FFlagAXUnifiedImpressionsOnThumbnail = AvatarExperienceFlags.FFlagAXUnifiedImpressionsOnThumbnail
local FFlagAXCatalogUseViewRecycler = AvatarExperienceFlags.FFlagAXCatalogUseViewRecycler
local ViewRecyclerImpressionsUtils = require(script.Parent.Utils.ViewRecyclerImpressionsUtils)

local function AnalyticsMetadataSelector(p)
	return p.AvatarExperience.AnalyticsMetadata
end

local function getImpressionDedupKey(instance)
	local ATTRIBUTE_PREFIX = UnifiedEventLogConstants.ATTRIBUTE_PREFIX
	local attribute = instance:GetAttribute(ATTRIBUTE_PREFIX .. "widgetId")
	local attribute2 = instance:GetAttribute(ATTRIBUTE_PREFIX .. "itemId")
	if attribute2 ~= nil then
		return string.format(
			"item|%s|%s|%s|%s|%s",
			tostring(attribute),
			tostring(attribute2),
			tostring(instance:GetAttribute(ATTRIBUTE_PREFIX .. "gridPositionRow")),
			tostring(instance:GetAttribute(ATTRIBUTE_PREFIX .. "gridPositionColumn")),
			tostring(instance:GetAttribute(ATTRIBUTE_PREFIX .. "itemPosition"))
		)
	end
	if attribute ~= nil then
		return "widget|" .. tostring(attribute)
	end
	if FFlagAXCatalogUseViewRecycler then
		local rowRelativeName = ViewRecyclerImpressionsUtils.getRowRelativeName(instance)
		if rowRelativeName ~= nil then
			return rowRelativeName
		end
	end
	return instance:GetFullName()
end

local function TagBasedImpressionsDetector(props)
	local avatarRoute
	local selectorSignal
	local selectorSignal2
	if not FFlagAXItemDetailsIxpExposure then
		avatarRoute = useAvatarRoute()
		selectorSignal = useSelectorSignal(selectSearchKeyword)
		selectorSignal2 = useSelectorSignal(AnalyticsMetadataSelector)
	end

	local ref = React.useRef({})
	local ref2
	if FFlagAXItemDetailsIxpExposure then
		ref2 = React.useRef({})
	end

	local filterImpressionFunc = React.useCallback(function(instance): boolean
		if FFlagAXUnifiedImpressionsOnThumbnail then
			if instance:GetAttribute(UnifiedEventLogConstants.SKIP_IMPRESSION_DETECTION) then
				return false
			end
			return not SeenImpressionsStore.hasSeen(UnifiedImpressions, getImpressionDedupKey(instance))
		end
		return not ref.current[instance:GetFullName()]
	end, {})

	local onImpressionsDetected = React.useCallback(
		function(visibleInstances)
			local visibleInstancesByFullName = {}

			for _, visibleInstance in visibleInstances do
				local fullName = visibleInstance:GetFullName()

				local v
				if FFlagAXUnifiedImpressionsOnThumbnail then
					v = SeenImpressionsStore.hasSeen(UnifiedImpressions, getImpressionDedupKey(visibleInstance))
				else
					v = ref.current[fullName]
				end

				if not v then
					if FFlagAXItemDetailsIxpExposure then
						visibleInstancesByFullName[fullName] = visibleInstance

						if not FFlagAXUnifiedImpressionsOnThumbnail and not ref2.current[fullName] then
							ref2.current[fullName] = visibleInstance.AncestryChanged:Connect(function()
								if not visibleInstance.Parent then
									ref.current[fullName] = nil
									if ref2.current[fullName] then
										ref2.current[fullName]:Disconnect()
										ref2.current[fullName] = nil
									end
								end
							end)
						end
					else
						local avatarScreenProperty = AvatarScreenProperties[avatarRoute.current.name]

						sendUnifiedEventLogForInstance(
							visibleInstance,
							Cryo.Dictionary.join(selectorSignal2(false), {
								action = UnifiedEventLogEnums.MarketplaceUnifiedAction.ITEM_IMPRESSION,
								surface = if avatarScreenProperty and avatarScreenProperty.analyticsData
									then avatarScreenProperty.analyticsData.unifiedLoggingSurface
									else nil,

								keyword = selectorSignal(false),
							}),
							{
								includeScreenSize = true,
								includeElementSizeAndPosition = true,
							}
						)
					end

					if FFlagAXUnifiedImpressionsOnThumbnail then
						SeenImpressionsStore.markSeen(UnifiedImpressions, getImpressionDedupKey(visibleInstance))
					else
						ref.current[fullName] = true
					end
				end
			end

			if FFlagAXItemDetailsIxpExposure and next(visibleInstancesByFullName) and props.extensions then
				for _, visibleInstance in visibleInstancesByFullName do
					for _, extension in props.extensions do
						extension({ visibleInstance = visibleInstance })
					end
				end
			end
		end,
		if FFlagAXItemDetailsIxpExposure then { props.extensions } else { avatarRoute, selectorSignal, selectorSignal2 }
	)

	if FFlagAXItemDetailsIxpExposure then
		React.useEffect(function()
			return function()
				for _, connection in ref2.current do
					if connection then
						connection:Disconnect()
					end
				end
				ref2.current = {}
			end
		end, {})
	end

	local collectObjectsFunc = React.useCallback(function(ancestor)
		if FFlagAXUnifiedImpressionsOnThumbnail then
			local instances = CollectionService:GetTagged(UnifiedEventLogConstants.TAG_NAME)
			if ancestor then
				local result = {}
				for _, instance in instances do
					if instance:IsDescendantOf(ancestor) then
						table.insert(result, instance)
					end
				end
				return result
			end
			return instances
		end
		return CollectionService:GetTagged(UnifiedEventLogConstants.TAG_NAME)
	end, {})

	return React.createElement(AvatarExperienceScreenSizeImpressionsDetector, {
		parentRef = props.parentRef,
		pageFilter = props.pageFilter,
		onRequestImpressionsSignal = props.requestImpressionsSignal,
		filterImpressionFunc = filterImpressionFunc,
		onImpressionsDetected = onImpressionsDetected,
		collectObjectsFunc = collectObjectsFunc,
	})
end

return TagBasedImpressionsDetector