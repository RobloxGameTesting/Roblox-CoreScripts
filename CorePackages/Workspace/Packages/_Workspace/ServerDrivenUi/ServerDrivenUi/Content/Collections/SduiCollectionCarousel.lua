local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local usePreferredTextSizeLineBudget = require(parent.SduiSharedUtilities).usePreferredTextSizeLineBudget
local CollectionViews = require(parent.CollectionViews)
local CollectionCarousel = CollectionViews.CollectionCarousel
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local CollectionItemSize = CollectionViewTypes.CollectionItemSize
local useCollectionImpressionsSignal = CollectionViews.useCollectionImpressionsSignal
local useCollectionLayoutParams = CollectionViews.useCollectionLayoutParams
local WaitForPropWrapper = require(parent.GameCollections).WaitForPropWrapper
local Impressions = require(parent.Impressions)
local FrameBoundsImpressionsTracker = Impressions.FrameBoundsImpressionsTracker
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker
local HoverTileCoordinator = require(parent.GameTile).HoverTileCoordinator
local ScrollDetector = require(parent.ScrollTelemetry).ScrollDetector
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local VideoUtils = require(parent.VideoUtils)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local getImpressionsTag = require(ServerDrivenUi.Analytics.getImpressionsTag)
local sendLegacyGameImpressionsForSdui = require(ServerDrivenUi.Analytics.sendLegacyGameImpressionsForSdui)
local reportUnifiedLoggingImpressions = SduiCoreSystem.reportUnifiedLoggingImpressions
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiCollectionAnalyticsBuilder = SduiCoreSystem.SduiCollectionAnalyticsBuilder
local SduiErrors = SduiCoreSystem.SduiErrors
local addSduiErrorContextFields = SduiCoreSystem.addSduiErrorContextFields
local SduiCollectionItem = require(ServerDrivenUi.Content.Collections.SduiCollectionItem)
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local useCollectionAnalyticsContext = require(parent.SduiSharedContent).useCollectionAnalyticsContext
local SduiFeedContext = require(parent.SduiSharedUtilities).SduiFeedContext
local useScrollTelemetryCallback = require(ServerDrivenUi.Analytics.useScrollTelemetryCallback)
local useUniformItemHeight = require(ServerDrivenUi.Content.Collections.useUniformItemHeight)
local ItemHeightMode = require(ServerDrivenUi.Content.Collections.ItemHeightMode)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppLayoutParamsInContext = SharedFlags.FFlagLuaAppLayoutParamsInContext
local FFlagLuaAppRespectClipAncestorImpressions = SharedFlags.FFlagLuaAppRespectClipAncestorImpressions
local FFlagLuaAppCompositionAlways = SharedFlags.FFlagLuaAppCompositionAlways
local FFlagLuaAppUseFrameBoundsImpressions = SharedFlags.FFlagLuaAppUseFrameBoundsImpressions
local FFlagSduiCarouselUseNestedImpressionsFeedContext = SharedFlags.FFlagSduiCarouselUseNestedImpressionsFeedContext
local FFlagSduiPreferredTextSizeLineBudgets = SharedFlags.FFlagSduiPreferredTextSizeLineBudgets

local v = {}

local function SduiCollectionCarousel(props)
	local appCompositionEnabled = FFlagLuaAppCompositionAlways
		or props.appCompositionEnabled
		or props.sduiContext.appCompositionEnabled
	local layoutOrder = props.layoutOrder
	local sduiContext = props.sduiContext
	local videoPlaybackContext = sduiContext.videoPlaybackContext

	local items = React.useMemo(function()
		if not props.items then
			return {}
		end
		for _, item in props.items do
			if props.itemTemplateKey and item.templateKey == nil then
				item.templateKey = props.itemTemplateKey
			end
		end

		if props.maxItemsToShow and #props.items > props.maxItemsToShow then
			local result = {}
			for k, item in props.items do
				if k == props.maxItemsToShow + 1 then
					if not props.overflowItem then
						break
					end
					table.insert(result, props.overflowItem)
					break
				end

				table.insert(result, item)
			end
			return result
		end
		return props.items
	end, { props.items, props.itemTemplateKey, props.maxItemsToShow, props.overflowItem })

	local guiObject, setGuiObject = React.useState(nil)

	local ref = React.useRef(nil)

	local viewportVideoAutoplayController =
		if videoPlaybackContext then videoPlaybackContext.viewportVideoAutoplayController else nil

	local onScrollStart = React.useCallback(function()
		if viewportVideoAutoplayController then
			viewportVideoAutoplayController:onScrollStart()
		end
	end, { viewportVideoAutoplayController })
	local onScrollSettled = React.useCallback(function(p: number)
		if viewportVideoAutoplayController then
			viewportVideoAutoplayController:onScrollSettled("X", p, { current = ref.current })
		end
	end, { viewportVideoAutoplayController, ref })

	local joined
	if props.layoutOverrides then
		joined = Cryo.Dictionary.join(props.layoutOverrides, { sideMargin = props.pageSideMargin })
	else
		joined = { sideMargin = props.pageSideMargin }
	end

	local v2
	if not FFlagLuaAppCompositionAlways then
		if FFlagLuaAppLayoutParamsInContext then
			local callback = React.useCallback(function(p)
				return sduiContext.getPageLayoutConfig(props.collectionItemSize)(p)
			end, { props.collectionItemSize, sduiContext.getPageLayoutConfig })
			v2 = SignalsReact.useSignalState(callback)
		else
			v2 = useCollectionLayoutParams(
				props.collectionItemSize or CollectionItemSize.Small,
				guiObject,
				false,
				joined
			)
		end
	end
	local len = if items then #items else 0

	local analyticsField = findAnalyticsField("componentType", props.analyticsContext.analyticsData or v)
		or SduiBuilder.getComponentType(props.componentConfig, sduiContext)

	local parentAnalyticsContext, v3 = useCollectionAnalyticsContext(
		props.analyticsContext,
		analyticsField,
		len,
		len,
		sduiContext,
		props.startRow,
		props.componentConfig.__isClientBinding
	)

	local ref2 = React.useRef({})

	local scrollViewPositionChangedSignal, v4 = useCollectionImpressionsSignal(props.scrollViewPositionChangedSignal)

	local value = if FFlagSduiCarouselUseNestedImpressionsFeedContext
		then React.useMemo(function()
			return {
				scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
				verticalScrollingFrameRef = props.verticalScrollingFrameRef,
				impressionsParentScrollingFrameRef = ref,
			}
		end, { scrollViewPositionChangedSignal, props.verticalScrollingFrameRef, ref })
		else nil

	local impressionsTag = getImpressionsTag(props.index, v3.current, sduiContext, props.debugName)

	local sendImpressions = React.useCallback(
		function(list)
			if items == nil or #items == 0 then
				if list and #list > 0 then
					local stringifyValue
					if parentAnalyticsContext then
						stringifyValue = SduiParseHelpers.stringifyValue(parentAnalyticsContext.analyticsData)
					end

					sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToLogImpressions, {
						componentType = "CollectionCarousel",
						name = impressionsTag,
						message = `Failed to log impressions. No configs. indexes: {table.concat(list, ",")} analytics: {stringifyValue}`,
					}, sduiContext.appPage)
				end
				return
			end
			assert(items, "itemConfigs must exist")

			if props.impressionEventName or not v3.current or v3.current.contentType ~= "Game" then
				reportUnifiedLoggingImpressions(
					sduiContext,
					list,
					ref2.current,
					v3.current,
					props.startRow,
					props.impressionEventName,
					props.skipItemImpressionsLog,
					impressionsTag
				)
			else
				if v3.current and v3.current.contentType == "Game" then
					sendLegacyGameImpressionsForSdui(
						list,
						ref2.current,
						items,
						parentAnalyticsContext,
						v3.current,
						props.startRow,
						sduiContext,
						nil,
						nil,
						impressionsTag
					)
				end

				reportUnifiedLoggingImpressions(
					sduiContext,
					list,
					ref2.current,
					v3.current,
					props.startRow
				)
			end
		end,
		{
			items,
			props.startRow,
			sduiContext,
			v3,
			ref2,
			parentAnalyticsContext,
			impressionsTag,
			props.impressionEventName,
			props.skipItemImpressionsLog,
		}
	)

	local tokens = useTokens()
	local scale = tokens.Config.UI.Scale
	local preferredTextSizeLineBudget
	if FFlagSduiPreferredTextSizeLineBudgets then
		preferredTextSizeLineBudget = usePreferredTextSizeLineBudget(props.preferredTextSizeLineCount)
	end

	local isUniform = props.itemHeightMode == ItemHeightMode.Uniform
	local uniformItemHeight = useUniformItemHeight(isUniform)
	local onItemSizeChanged = uniformItemHeight.onItemSizeChanged

	local hasMeasuredMaxHeight = if uniformItemHeight then uniformItemHeight.measuredMaxHeight ~= nil else false

	local v5
	if isUniform then
		local measuredMaxHeight = uniformItemHeight.measuredMaxHeight
		if measuredMaxHeight and measuredMaxHeight > 0 then
			v5 = UDim.new(0, measuredMaxHeight / scale)
		end
	elseif props.itemHeightMode ~= ItemHeightMode.Auto then
		v5 = props.itemHeightFromWidth
	end

	local flag = v5 == nil and #items > 0

	local getItemHeight = React.useCallback(
		function(x: number)
			if isUniform then
				local measuredMaxHeight = uniformItemHeight.measuredMaxHeight
				if measuredMaxHeight and measuredMaxHeight > 0 then
					return measuredMaxHeight
				end
				return 0
			end
			if v5 then
				return x * v5.Scale + v5.Offset * scale + (preferredTextSizeLineBudget or 0)
			end
			return 0
		end,
		{
			isUniform,
			v5,
			uniformItemHeight.measuredMaxHeight,
			scale,
			if FFlagSduiPreferredTextSizeLineBudgets then preferredTextSizeLineBudget else nil,
		}
	)

	local renderItem = React.useCallback(
		function(props2, itemPosition: number, size, _)
			if not props2 then
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilItem, {
					componentType = "CollectionCarousel",
					name = impressionsTag,
					message = `Nil item in CollectionCarousel.renderItem at index {itemPosition}`,
				}, sduiContext.appPage)
				return React.createElement(React.Fragment), "nil"
			end

			local analyticsField = findAnalyticsField("componentType", props2.analyticsData or v)
				or SduiBuilder.getComponentType(props2, sduiContext)

			if not analyticsField then
				local v6 = {
					componentType = "CollectionCarousel",
					name = impressionsTag,
					message = `Nil componentType in CollectionCarousel.renderItem at index {itemPosition}`,
				}
				if FFlagSduiErrorPaths then
					addSduiErrorContextFields(v6, props2.errorContext)
				end
				sduiContext.dependencies.logger.reportError(
					SduiErrors.SduiErrorType.NilComponentType,
					v6,
					sduiContext.appPage
				)
				return React.createElement(React.Fragment), "nil"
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
				parentAnalyticsContext = if props2.__isClientBinding then nil else parentAnalyticsContext,
				extraLocalProps = {
					scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
					verticalScrollingFrameRef = props.verticalScrollingFrameRef,
					index = itemPosition,
					selectionOrder = if not props.disableSelectionOrder and props.selectionOrderBase
						then props.selectionOrderBase + itemPosition
						else nil,

					size = if isUniform and hasMeasuredMaxHeight then UDim2.new(1, 0, 1, 0) else nil,
				},
				debugName = `{analyticsField}_{itemPosition}`,
				localAnalyticsData = localAnalyticsData,
			})

			return React.createElement(SduiCollectionItem, {
				index = itemPosition,
				impressionsTag = impressionsTag,
				automaticSize = if flag or isUniform then Enum.AutomaticSize.Y else nil,
				size = size,
				onItemSizeChanged = if isUniform then onItemSizeChanged else nil,
				minHeightBinding = if isUniform then uniformItemHeight.measuredMaxHeightBinding else nil,
			}, { Item = element }), analyticsField or "unknown"
		end,
		{
			sduiContext,
			props.analyticsContext,
			props.scrollViewPositionChangedSignal,
			props.verticalScrollingFrameRef,
			parentAnalyticsContext,
			flag,
			impressionsTag,
			props.index,
			props.disableSelectionOrder,
			props.selectionOrderBase,
			isUniform,
			onItemSizeChanged,
			hasMeasuredMaxHeight,
			uniformItemHeight.measuredMaxHeightBinding,
		}
	)

	local elements = React.useMemo(function()
		local elements
		if props.children then
			elements = {}
			for k, child in props.children do
				elements[k] = React.cloneElement(child, {
					parentAnalyticsContext = parentAnalyticsContext,
				})
			end
		end
		return elements
	end, { parentAnalyticsContext, props.children })

	local onScrollButtonEnter = React.useCallback(function()
		HoverTileCoordinator.default:reset()
	end, {})

	local sendScrollEvent = useScrollTelemetryCallback(ref, v3, sduiContext)

	local headerComponent = React.useMemo(
		function()
			if props.headerComponent then
				return React.cloneElement(props.headerComponent, {
					parentAnalyticsContext = parentAnalyticsContext,
					extraLocalProps = {
						sideMargin = 0,

						appCompositionEnabled = appCompositionEnabled,
						scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
						verticalScrollingFrameRef = props.verticalScrollingFrameRef,
						startRow = props.startRow,
						numUpdatesToDelayImpressions = props.numUpdatesToDelayImpressions,
						index = props.index,
					},
				})
			end
			return nil
		end,
		{
			parentAnalyticsContext,
			props.headerComponent,
			appCompositionEnabled,
			props.scrollViewPositionChangedSignal,
			props.verticalScrollingFrameRef,
			props.startRow,
			props.numUpdatesToDelayImpressions,
			props.index,
		}
	)

	local focusNavActions = React.useMemo(function()
		if props.focusNavActionsComponent then
			return React.cloneElement(props.focusNavActionsComponent, {
				parentAnalyticsContext = parentAnalyticsContext,
				extraLocalProps = { guiObject = guiObject },
			})
		end
		return nil
	end, { parentAnalyticsContext, props.focusNavActionsComponent, guiObject })

	local children = React.createElement(CollectionCarousel, {
		collectionItemSize = if appCompositionEnabled then props.collectionItemSize else nil,
		onReachedThresholdFromEnd = props.onScrollToEnd,
		thresholdFromEnd = props.scrollThresholdFromEnd,
		containerRef = setGuiObject,
		scrollingFrameRef = ref,
		getItemHeight = getItemHeight,
		items = items,
		renderItem = renderItem,
		numColumns = if appCompositionEnabled then props.numColumnsOverride else v2.numColumns,
		fractionalItemAmount = if appCompositionEnabled then nil else v2.fractionalItemAmount,
		columnGap = if appCompositionEnabled then nil else v2.columnGap,
		sideMargin = if appCompositionEnabled then nil else v2.sideMargin,
		onViewableItemsChanged = v4,
		onChangeCanvasPosition = v4,
		LayoutOrder = layoutOrder,
		scrollingEnabledOverride = props.scrollingEnabledOverride,
		AutomaticSize = if flag or isUniform then Enum.AutomaticSize.Y else nil,
		headerComponent = headerComponent,
		backgroundMuralUrl = props.backgroundMuralUrl,
		onScrollButtonEnter = onScrollButtonEnter,
		numItemsToRenderOffScreen = props.numItemsToRenderOffScreen,
		enableHoverOverflow = props.enableHoverOverflow,
		testId = if props.testId then props.testId else "--sdui-collection-carousel",
	})

	return React.createElement(
		React.Fragment,
		nil,
		Cryo.Dictionary.join(elements or v, {
			CollectionCarousel = if FFlagSduiCarouselUseNestedImpressionsFeedContext and value
				then React.createElement(SduiFeedContext.Provider, { value = value }, children)
				else children,

			ImpressionDetector = React.createElement(WaitForPropWrapper, {
				waitForProp = props.startRow,
				maxUpdatesToDelay = props.numUpdatesToDelayImpressions,
				wrappedComponent = if FFlagLuaAppUseFrameBoundsImpressions or props.shouldUseFrameBoundsForImpressions
					then React.createElement(FrameBoundsImpressionsTracker, {
						parentRef = ref,
						pageContext = sduiContext.routeName or sduiContext.appPage,
						impressionsTag = impressionsTag,
						scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
						sendImpressions = sendImpressions,
						dataUpdatedTimestamp = props.sduiContext.dataUpdatedTimestamp,
						respectClipAncestors =
							if FFlagLuaAppRespectClipAncestorImpressions then props.respectClipAncestors else nil,
					})
					else React.createElement(ScreenSizeImpressionsTracker, {
						parentRef = ref,
						pageContext = sduiContext.routeName or sduiContext.appPage,
						impressionsTag = impressionsTag,
						scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
						sendImpressions = sendImpressions,
						dataUpdatedTimestamp = props.sduiContext.dataUpdatedTimestamp,
					}),
			}),
			ScrollDetector = React.createElement(ScrollDetector, {
				scrollingFrameRef = ref,
				sendScrollEvent = sendScrollEvent,
				onScrollStart = onScrollStart,
				onScrollSettled = onScrollSettled,
			}),
			FocusNavActions = focusNavActions,
		})
	)
end

return React.memo(SduiCollectionCarousel)