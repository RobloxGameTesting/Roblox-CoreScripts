local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogItemInformationPopover = AvatarExperienceFlags.FFlagAXCatalogItemInformationPopover
local FFlagAXDeferLookImpressionsForHydration = AvatarExperienceFlags.FFlagAXDeferLookImpressionsForHydration
local FFlagAXSduiSortSessionImpressionDedup = AvatarExperienceFlags.FFlagAXSduiSortSessionImpressionDedup
local FFlagAXSduiSeeAllClickLogging = AvatarExperienceFlags.FFlagAXSduiSeeAllClickLogging
local FFlagAXSduiSponsoredItemClickTracking = AvatarExperienceFlags.FFlagAXSduiSponsoredItemClickTracking
local FFlagAXWidgetTileRemoveUnusedProps = AvatarExperienceFlags.FFlagAXWidgetTileRemoveUnusedProps

local RoactUtils = require(parent.RoactUtils)
local useStore = RoactUtils.Hooks.RoactRodux.useStore

local WidgetConstants = require(AvatarExperienceCatalog.WidgetConstants)
local getFooterVisibilityFromItemFooters = require(AvatarExperienceCatalog.Utils.getFooterVisibilityFromItemFooters)
local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)

local selectHydratedLookType = require(AvatarExperienceCatalog.State.Selectors.selectHydratedLookType)

local useCatalogPageMonolithDependencies = require(AvatarExperienceCatalog.Providers.useCatalogPageMonolithDependencies)
local useOnRequestImpressionsSignal = require(script.Parent.Parent.Hooks.useOnRequestImpressionsSignal)
local useHydrateCatalogSortOnDemandEffect = require(script.Parent.Parent.Hooks.useHydrateCatalogSortOnDemandEffect)

local useAddUnifiedLoggingToCatalogSortEffect = require(script.Parent.Parent.Hooks.useAddUnifiedLoggingToCatalogSortEffect)
local useFirstSeenImpressionFilter = require(script.Parent.Parent.Hooks.useFirstSeenImpressionFilter)
local useSessionSeenImpressionFilter = require(script.Parent.Parent.Hooks.useSessionSeenImpressionFilter)
local useDeferLooksWithoutHydrationFilter = require(script.Parent.Parent.Hooks.useDeferLooksWithoutHydrationFilter)
local useComposedImpressionFilter = require(script.Parent.Parent.Hooks.useComposedImpressionFilter)

local useOnCatalogSortImpressionsDetectedCallback = require(script.Parent.Parent.Hooks.useOnCatalogSortImpressionsDetectedCallback)
local useOpenInformationPopover = require(script.Parent.Parent.Hooks.useOpenInformationPopover)
local useCatalogSortSeeAllLogging = require(script.Parent.Parent.Hooks.useCatalogSortSeeAllLogging)

local CatalogItemGroupSortView = require(script.Parent.CatalogItemGroupSortView)

local function computeItemWidth(rowWidth: number, itemsPerRow: number, medium: number): number -- 1 equivalent call inferred from this helper
	local itemsPerRow2 = if itemsPerRow > 0 then itemsPerRow else 1
	local product = (itemsPerRow2 - 1) * medium
	local clamped = math.max(0, rowWidth - product)
	return math.floor(clamped / itemsPerRow2)
end

local function useCatalogItemGroupSortViewModel(data)
	local catalogPageMonolithDependencies = useCatalogPageMonolithDependencies()
	local widgetTileWithImpressionsTagging = catalogPageMonolithDependencies.WidgetTileWithImpressionsTagging

	local tokens = useTokens()

	local widgetInfo = data.widgetInfo
	local widgetConfiguration = data.widgetConfiguration
	local itemsPerRow = data.itemsPerRow
	local rowCount = data.rowCount or 1

	local ref = React.useRef(nil)
	local onItemsUpdatedSignal = useOnRequestImpressionsSignal()

	local catalogSortSeeAllLogging
	local v
	if FFlagAXSduiSeeAllClickLogging then
		catalogSortSeeAllLogging, v = useCatalogSortSeeAllLogging(data.onSeeAll, data.widgetAnalyticsInfo)
	end

	local id = widgetInfo and widgetInfo.id or ""
	local text = "WIDGET_ITEM_GROUP" .. "_" .. id

	local seenImpressionFilter = useFirstSeenImpressionFilter(id)
	if FFlagAXSduiSortSessionImpressionDedup then
		seenImpressionFilter = useSessionSeenImpressionFilter(id)
	end

	local deferLooksWithoutHydrationFilter = useDeferLooksWithoutHydrationFilter(widgetInfo)
	local composedImpressionFilter = useComposedImpressionFilter({
		deferLooksWithoutHydrationFilter,
		seenImpressionFilter,
	})
	local filterImpressionFunc
	if FFlagAXDeferLookImpressionsForHydration then
		filterImpressionFunc = composedImpressionFilter
	else
		filterImpressionFunc = seenImpressionFilter
	end

	local refCache = React.useMemo(function()
		return setmetatable({}, {
			__index = function(self, key)
				local ref = React.createRef()
				rawset(self, key, ref)
				return ref
			end,
		})
	end, {})

	local store = useStore()

	local medium = tokens.Gap.Medium
	local rowWidth = data.rowWidth or 0
	local xOffset = computeItemWidth(rowWidth, itemsPerRow, medium) -- inferred equivalent call

	useHydrateCatalogSortOnDemandEffect(widgetInfo, widgetConfiguration, itemsPerRow)

	local localization = useLocalization({
		widgetTitle = if widgetInfo and widgetInfo.template then widgetInfo.template.title else nil,
		widgetDescription = if widgetInfo and widgetInfo.template then widgetInfo.template.description else nil,
	})

	local title
	local description
	local informationPopoverText
	if widgetInfo and widgetInfo.template then
		title = if widgetInfo.template.title then localization.widgetTitle else widgetInfo.template.localizedTitle
		if widgetInfo.template.description then
			description = localization.widgetDescription
		else
			description = widgetInfo.template.localizedDescription
		end
		if FFlagAXCatalogItemInformationPopover then
			informationPopoverText = widgetInfo.template.informationPopoverText
		end
	end

	local onInformationIconActivated
	if FFlagAXCatalogItemInformationPopover then
		onInformationIconActivated = useOpenInformationPopover(title, informationPopoverText)
	end

	local itemFooters = if widgetInfo and widgetInfo.template then widgetInfo.template.itemFooters else nil
	local footerVisibility = getFooterVisibilityFromItemFooters(itemFooters)

	local ITEM_GROUP = UnifiedEventLogEnums.WidgetUiTreatment.ITEM_GROUP

	useAddUnifiedLoggingToCatalogSortEffect({
		containerRef = ref,
		widgetInfo = widgetInfo,
		widgetAnalyticsInfo = data.widgetAnalyticsInfo,
		widgetRow = data.widgetRow,
		uiTreatmentType = ITEM_GROUP,
		seeAllRef = if FFlagAXSduiSeeAllClickLogging then catalogSortSeeAllLogging else nil,
		seeAllCallback = if FFlagAXSduiSeeAllClickLogging then data.onSeeAll else nil,
	})

	local function buildPerTileAnalyticsInfo(p, index: number)
		local lookType

		if not FFlagAXDeferLookImpressionsForHydration and p.type == ItemTypeEnum.Look then
			lookType = selectHydratedLookType(store:getState(), p.id)
		end

		return Cryo.Dictionary.join(data.widgetAnalyticsInfo, {
			itemPosition = index,
			itemId = p.id,
			itemType = p.type,
			lookType = lookType,
			themeId = widgetInfo and widgetInfo.tagId,
			gridPositionRow = data.widgetRow,
			gridPositionColumn = index,
			uiTreatmentType = ITEM_GROUP,
		})
	end

	local adTrackingDataByItemId = data.adTrackingDataByItemId

	local function renderTile(p, index: number)
		local perTileAnalyticsInfo = buildPerTileAnalyticsInfo(p, index)

		return React.createElement(widgetTileWithImpressionsTagging, {
			size = UDim2.new(0, xOffset, 0, 0),
			cardStyle = if widgetInfo and widgetInfo.template then widgetInfo.template.cardStyle else nil,
			contentType = p.type or WidgetConstants.ContentType.Asset,
			tileContentType = if FFlagAXWidgetTileRemoveUnusedProps then nil else widgetInfo and widgetInfo.type,
			contentId = p.id or "",
			index = index,
			refCache = refCache,
			resultsListRef = data.gridRef,
			itemDetailsPeekViewRefs = data.itemDetailsPeekViewRefs,
			itemsPerRow = itemsPerRow,
			analyticsItemCountPerPage = itemsPerRow,
			isCreatorNameVisible = footerVisibility.isCreatorNameVisible,
			isTitleVisible = footerVisibility.isTitleVisible,
			isPriceVisible = footerVisibility.isPriceVisible,
			impressionsTag = text,
			widgetAnalyticsInfo = perTileAnalyticsInfo,
			onThumbnailLoaded = data.onThumbnailLoaded,
			adTrackingData = if FFlagAXSduiSponsoredItemClickTracking and adTrackingDataByItemId and p.id
				then adTrackingDataByItemId[p.id]
				else nil,
		})
	end

	local content = if widgetInfo then widgetInfo.content else nil
	local range = React.useMemo(function()
		return Cryo.List.getRange(content or {}, 1, rowCount * itemsPerRow)
	end, { content, rowCount, itemsPerRow })

	local onImpressionsDetected = useOnCatalogSortImpressionsDetectedCallback({
		widgetInfo = widgetInfo,
		widgetAnalyticsInfo = data.widgetAnalyticsInfo,
		widgetRow = data.widgetRow,
		itemsPerRow = itemsPerRow,
		uiTreatmentType = ITEM_GROUP,
	})

	return {
		headerText = title,
		headerDescription = description,
		informationPopoverText = informationPopoverText,
		onInformationIconActivated = onInformationIconActivated,
		seeAllCallback = if FFlagAXSduiSeeAllClickLogging then v else data.onSeeAll,
		seeAllRef = if FFlagAXSduiSeeAllClickLogging then catalogSortSeeAllLogging else nil,
		itemsPerRow = itemsPerRow,
		itemGap = medium,
		gridItems = range,
		renderTile = renderTile,
		containerRef = ref,
		impressionsKey = text,
		widgetRow = data.widgetRow,
		onItemsUpdatedSignal = onItemsUpdatedSignal,
		onImpressionsDetected = onImpressionsDetected,
		filterImpressionFunc = filterImpressionFunc,
		horizontalMargin = data.horizontalMargin,
		widgetId = id,
	}
end

return useCatalogItemGroupSortViewModel