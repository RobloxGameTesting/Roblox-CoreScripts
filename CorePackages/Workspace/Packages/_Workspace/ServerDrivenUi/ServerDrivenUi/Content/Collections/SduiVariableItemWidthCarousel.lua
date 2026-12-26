local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local SignalsReact = require(parent.SignalsReact)
local CollectionViews = require(parent.CollectionViews)
local useCollectionImpressionsSignal = CollectionViews.useCollectionImpressionsSignal
local useCollectionLayoutParams = CollectionViews.useCollectionLayoutParams
local VariableItemWidthCarousel = require(parent.VariableItemWidthCarousel).VariableItemWidthCarousel
local WaitForPropWrapper = require(parent.GameCollections).WaitForPropWrapper
local Impressions = require(parent.Impressions)
local FrameBoundsImpressionsTracker = Impressions.FrameBoundsImpressionsTracker
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker
local ScrollDetector = require(parent.ScrollTelemetry).ScrollDetector
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local reportUnifiedLoggingImpressions = SduiCoreSystem.reportUnifiedLoggingImpressions
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiCollectionAnalyticsBuilder = SduiCoreSystem.SduiCollectionAnalyticsBuilder
local SduiComponentType = SduiCoreSystem.SduiComponentType
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers

local SduiCollectionItem = require(ServerDrivenUi.Content.Collections.SduiCollectionItem)
local getImpressionsTag = require(ServerDrivenUi.Analytics.getImpressionsTag)
local useCollectionAnalyticsContext = require(parent.SduiSharedContent).useCollectionAnalyticsContext
local useScrollTelemetryCallback = require(ServerDrivenUi.Analytics.useScrollTelemetryCallback)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppCompositionAlways = SharedFlags.FFlagLuaAppCompositionAlways
local FFlagLuaAppLayoutParamsInContext = SharedFlags.FFlagLuaAppLayoutParamsInContext
local FFlagLuaAppRespectClipAncestorImpressions = SharedFlags.FFlagLuaAppRespectClipAncestorImpressions
local FFlagLuaAppUseFrameBoundsImpressions = SharedFlags.FFlagLuaAppUseFrameBoundsImpressions
local FFlagSduiOptionSelectorHeaderComponent = SharedFlags.FFlagSduiOptionSelectorHeaderComponent
local FFlagSduiOptionSelectorAnchorTag = SharedFlags.FFlagSduiOptionSelectorAnchorTag
local FFlagSduiOptionSelectorRowSkipLoadingImpressions = SharedFlags.FFlagSduiOptionSelectorRowSkipLoadingImpressions

local v = {}

local function SduiVariableItemWidthCarousel(props)
	local sduiContext = props.sduiContext

	local v2 = FFlagLuaAppCompositionAlways or props.appCompositionEnabled or sduiContext.appCompositionEnabled

	local items = props.items or v
	local len = #items

	local tokens = useTokens()
	local itemHeight = props.itemHeight or tokens.Size.Size_800
	local itemPadding = props.itemPadding or tokens.Padding.XSmall

	local state, ref = React.useState(nil)

	local v3 = { sideMargin = props.pageSideMargin }

	local v4
	if not FFlagLuaAppCompositionAlways then
		if FFlagLuaAppLayoutParamsInContext then
			local callback = React.useCallback(function(p)
				return sduiContext.getPageLayoutConfig("Small")(p)
			end, { sduiContext.getPageLayoutConfig })
			v4 = SignalsReact.useSignalState(callback)
		else
			v4 = useCollectionLayoutParams("Small", state, false, v3)
		end
	end
	local sideMargin
	if props.sideMargin ~= nil then
		sideMargin = props.sideMargin
	elseif v2 then
		sideMargin = 0
	else
		sideMargin = v4.sideMargin
	end

	local analyticsField = findAnalyticsField("componentType", props.analyticsContext.analyticsData or v)
		or SduiBuilder.getComponentType(props.componentConfig, sduiContext)
		or SduiComponentType.VariableItemWidthCarousel

	local collectionAnalyticsContext, v5 = useCollectionAnalyticsContext(
		props.analyticsContext,
		analyticsField,
		len,
		len,
		sduiContext,
		props.startRow,
		props.componentConfig.__isClientBinding
	)

	local ref2 = React.useRef({})
	local state2, setState = React.useState({})
	local ref3 = React.useRef(nil)

	local scrollViewPositionChangedSignal, onCanvasPositionChanged = useCollectionImpressionsSignal(props.scrollViewPositionChangedSignal)

	local impressionsTag = getImpressionsTag(props.index, v5.current, sduiContext, props.debugName)

	local onItemSizeChanged = React.useCallback(function(key: number, guiObject)
		local x = guiObject.AbsoluteSize.X

		if x <= 0 then
			return
		end

		setState(function(dict)
			if dict[key] == x then
				return dict
			end

			local clone = table.clone(dict)
			clone[key] = x
			return clone
		end)
	end, {})

	local calculateItemWidth = React.useCallback(function(key: number)
		return state2[key] or 0
	end, { state2 })

	local sendImpressions = React.useCallback(
		function(list)
			if len == 0 then
				if list and #list > 0 then
					local stringifyValue
					if collectionAnalyticsContext then
						stringifyValue = SduiParseHelpers.stringifyValue(collectionAnalyticsContext.analyticsData)
					end

					sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToLogImpressions, {
						componentType = "VariableItemWidthCarousel",
						name = impressionsTag,
						message = `Failed to log impressions. No configs. indexes: {table.concat(list, ",")} analytics: {stringifyValue}`,
					}, sduiContext.appPage)
				end
				return
			end

			reportUnifiedLoggingImpressions(
				sduiContext,
				list,
				ref2.current,
				v5.current,
				props.startRow,
				props.impressionEventName,
				props.skipItemImpressionsLog
			)
		end,
		{
			len,
			sduiContext,
			ref2,
			v5,
			props.startRow,
			props.impressionEventName,
			props.skipItemImpressionsLog,
			collectionAnalyticsContext,
			impressionsTag,
		}
	)

	local sendScrollEvent = useScrollTelemetryCallback(ref3, v5, sduiContext)

	local renderItem = React.useCallback(
		function(props2, itemPosition: number)
			if not props2 then
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilItem, {
					componentType = "VariableItemWidthCarousel",
					name = impressionsTag,
					message = `Nil item in VariableItemWidthCarousel.renderItem at index {itemPosition}`,
				}, sduiContext.appPage)
				return React.createElement(React.Fragment)
			end

			local analyticsField = findAnalyticsField("componentType", props2.analyticsData or v)
				or SduiBuilder.getComponentType(props2, sduiContext)

			if not analyticsField then
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilComponentType, {
					componentType = "VariableItemWidthCarousel",
					name = impressionsTag,
					message = `Nil componentType in VariableItemWidthCarousel.renderItem at index {itemPosition}`,
				}, sduiContext.appPage)
				return React.createElement(React.Fragment)
			end

			local localAnalyticsData = {
				itemPosition = itemPosition,
				itemComponentType = analyticsField,
				componentType = analyticsField,
			}

			ref2.current[itemPosition] = SduiCollectionAnalyticsBuilder.buildAndValidateItemAnalyticsData(
				sduiContext,
				props2.analyticsData,
				nil,
				localAnalyticsData,
				analyticsField,
				nil,
				if FFlagSduiErrorPaths then props2.errorContext else nil
			)

			local sduiComponentWrapper = getSduiComponentWrapper(props2)
			local element = React.createElement(sduiComponentWrapper, {
				componentConfig = props2,
				sduiContext = sduiContext,
				parentAnalyticsContext = if props2.__isClientBinding then nil else collectionAnalyticsContext,
				extraLocalProps = {
					index = itemPosition,
					scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
					verticalScrollingFrameRef = props.verticalScrollingFrameRef,
					selectionOrder = if props.selectionOrderBase then props.selectionOrderBase + itemPosition else nil,
				},
				debugName = `{analyticsField}_{itemPosition}`,
				localAnalyticsData = localAnalyticsData,
			})

			return React.createElement(SduiCollectionItem, {
				index = itemPosition,
				impressionsTag = impressionsTag,
				automaticSize = Enum.AutomaticSize.X,
				size = UDim2.new(0, 0, 0, itemHeight),
				onItemSizeChanged = onItemSizeChanged,
				tag = if FFlagSduiOptionSelectorAnchorTag and props.itemTags then props.itemTags[itemPosition] else nil,
			}, { Item = element })
		end,
		{
			sduiContext,
			collectionAnalyticsContext,
			impressionsTag,
			itemHeight,
			onItemSizeChanged,
			props.scrollViewPositionChangedSignal,
			props.verticalScrollingFrameRef,
			props.selectionOrderBase,
			if FFlagSduiOptionSelectorAnchorTag then props.itemTags else nil,
		}
	)

	return React.createElement(React.Fragment, nil, {
		Carousel = React.createElement(VariableItemWidthCarousel, {
			ref = ref,
			LayoutOrder = props.layoutOrder,
			Position = props.position,
			title = props.title or "",
			subtitle = props.subtitle,
			headerComponent = if FFlagSduiOptionSelectorHeaderComponent then props.headerComponent else nil,
			calculateItemWidth = calculateItemWidth,
			scrollButtonsEnabled = props.scrollButtonsEnabled,
			scrollSpeed = props.scrollSpeed,
			items = items,
			itemHeight = itemHeight,
			itemPadding = itemPadding,
			onCanvasPositionChanged = onCanvasPositionChanged,
			renderItem = renderItem,
			scrollingFrameRef = ref3,
			sideMargin = sideMargin,
		}),
		ImpressionDetector = if FFlagSduiOptionSelectorRowSkipLoadingImpressions and props.disableImpressionsDetector
			then nil
			else React.createElement(WaitForPropWrapper, {
				waitForProp = props.startRow,
				maxUpdatesToDelay = props.numUpdatesToDelayImpressions,
				wrappedComponent = React.createElement(
					if FFlagLuaAppUseFrameBoundsImpressions or props.shouldUseFrameBoundsForImpressions then FrameBoundsImpressionsTracker else ScreenSizeImpressionsTracker,
					{
						parentRef = ref3,
						pageContext = sduiContext.routeName or sduiContext.appPage,
						impressionsTag = impressionsTag,
						scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
						sendImpressions = sendImpressions,
						dataUpdatedTimestamp = props.sduiContext.dataUpdatedTimestamp,
						respectClipAncestors =
							if FFlagLuaAppRespectClipAncestorImpressions then props.respectClipAncestors else nil,
					}
				),
			}),

		ScrollDetector = React.createElement(ScrollDetector, {
			scrollingFrameRef = ref3,
			sendScrollEvent = sendScrollEvent,
		}),
	})
end

return React.memo(SduiVariableItemWidthCarousel)