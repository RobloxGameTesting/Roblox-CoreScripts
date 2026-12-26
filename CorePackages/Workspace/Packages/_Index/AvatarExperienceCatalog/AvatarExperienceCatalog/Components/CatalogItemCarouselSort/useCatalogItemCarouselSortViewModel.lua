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

local CatalogItemCarouselSortView = require(script.Parent.CatalogItemCarouselSortView)

local defineFastInt = game:DefineFastInt("AXCarouselLoadingBuffer", 1)
local defineFastInt2 = game:DefineFastInt("AXCarouselPeakFraction", 33)
local defineFastInt3 = game:DefineFastInt("AXCarouselItemsBasedOnFrameSize", 3)

local carouselArrowStyleProps = {
	leftPosition = 28,
	rightPosition = 15,
}

local function computeItemWidth(rowWidth: number, p: number, medium: number): number -- 1 equivalent call inferred from this helper
	local v = if p > 0 then p else 1
	local product = (v - 1) * medium
	local clamped = math.max(0, rowWidth - product)
	return math.floor(clamped / v)
end

local function useCatalogItemCarouselSortViewModel(data, ref)
	local catalogPageMonolithDependencies = useCatalogPageMonolithDependencies()
	local widgetTileWithImpressionsTagging = catalogPageMonolithDependencies.WidgetTileWithImpressionsTagging

	local tokens = useTokens()

	local widgetInfo = data.widgetInfo
	local widgetConfiguration = data.widgetConfiguration
	local itemsPerRow = data.itemsPerRow

	local ref2 = React.useRef(nil)
	local onItemsUpdatedSignal = useOnRequestImpressionsSignal()

	local catalogSortSeeAllLogging
	local v
	if FFlagAXSduiSeeAllClickLogging then
		catalogSortSeeAllLogging, v = useCatalogSortSeeAllLogging(data.onSeeAll, data.widgetAnalyticsInfo)
	end

	local id = widgetInfo and widgetInfo.id or ""
	local text = "WIDGET_CAROUSEL" .. "_" .. id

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

	local len = if widgetInfo and widgetInfo.content then #widgetInfo.content else 0

	local v2 = itemsPerRow * defineFastInt3 - defineFastInt3 + 1

	local min = math.min(len, v2)

	local medium = tokens.Gap.Medium
	local rowWidth = data.rowWidth or 0

	local itemWidth = computeItemWidth(rowWidth, itemsPerRow + defineFastInt2 / 100, medium) -- inferred equivalent call
	local canvasWidth = min * itemWidth + math.max(0, min - 1) * medium

	local state, setState = React.useState({
		cardWindowStart = 1,
		cardWindowIndex = 1,
	})

	useHydrateCatalogSortOnDemandEffect(widgetInfo, widgetConfiguration, itemsPerRow)

	local onScrollChanged = React.useCallback(function(scrollingFrame)
		if not scrollingFrame then
			return
		end
		local x = scrollingFrame.CanvasPosition.X
		local clamped = math.max(1, itemWidth + medium)
		local cardWindowStart = math.max(1, math.floor(x / clamped))
		local cardWindowIndex = math.max(0, math.floor(x / clamped)) + 1

		if cardWindowStart ~= state.cardWindowStart or cardWindowIndex ~= state.cardWindowIndex then
			setState({ cardWindowStart = cardWindowStart, cardWindowIndex = cardWindowIndex })
			onItemsUpdatedSignal:fire()
		end
	end, { state, itemWidth, medium, onItemsUpdatedSignal })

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

	local carousel = UnifiedEventLogEnums.WidgetUiTreatment.CAROUSEL

	useAddUnifiedLoggingToCatalogSortEffect({
		containerRef = ref2,
		widgetInfo = widgetInfo,
		widgetAnalyticsInfo = data.widgetAnalyticsInfo,
		widgetRow = data.widgetRow,
		uiTreatmentType = carousel,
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
			uiTreatmentType = carousel,
		})
	end

	local function renderTile(p, index: number)
		local perTileAnalyticsInfo = buildPerTileAnalyticsInfo(p, index)

		return React.createElement(widgetTileWithImpressionsTagging, {
			size = UDim2.new(0, itemWidth, 0, 0),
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
		})
	end

	local count = math.min(min, state.cardWindowStart + itemsPerRow + defineFastInt)

	local content = if widgetInfo then widgetInfo.content else nil
	local visibleItems = React.useMemo(function()
		local content2 = content or {}
		local result = {}
		for i = 1, count do
			local entry = content2[i]
			table.insert(result, {
				id = if entry then entry.id else nil,
				type = if entry then entry.type else nil,
				absoluteIndex = i,
				gridInformation = { row = 1, column = i },
			})
		end
		return result
	end, { content, count })

	local onImpressionsDetected = useOnCatalogSortImpressionsDetectedCallback({
		widgetInfo = widgetInfo,
		widgetAnalyticsInfo = data.widgetAnalyticsInfo,
		widgetRow = data.widgetRow,
		itemsPerRow = itemsPerRow,
		uiTreatmentType = carousel,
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
		itemWidth = itemWidth,
		canvasWidth = canvasWidth,
		carouselItemCount = math.max(1, min),
		carouselIndex = state.cardWindowIndex,
		visibleItems = visibleItems,
		renderTile = renderTile,
		onScrollChanged = onScrollChanged,
		containerRef = ref2,
		impressionsKey = text,
		widgetRow = data.widgetRow,
		onItemsUpdatedSignal = onItemsUpdatedSignal,
		onImpressionsDetected = onImpressionsDetected,
		filterImpressionFunc = filterImpressionFunc,
		carouselMargin = tokens.Margin.Large,
		carouselArrowStyleProps = carouselArrowStyleProps,
		horizontalMargin = data.horizontalMargin,
		widgetId = id,
		ref = ref,
	}
end

return useCatalogItemCarouselSortViewModel