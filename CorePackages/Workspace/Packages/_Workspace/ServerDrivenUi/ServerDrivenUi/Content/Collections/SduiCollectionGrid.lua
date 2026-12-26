local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local CollectionViews = require(parent.CollectionViews)
local CollectionGrid = CollectionViews.CollectionGrid
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local CollectionItemSize = CollectionViewTypes.CollectionItemSize
local useCollectionImpressionsSignal = CollectionViews.useCollectionImpressionsSignal
local useCollectionLayout = CollectionViews.useCollectionLayout
local useCollectionLayoutParams = CollectionViews.useCollectionLayoutParams
local GameCollections = require(parent.GameCollections)
local WaitForPropWrapper = GameCollections.WaitForPropWrapper
local Impressions = require(parent.Impressions)
local FrameBoundsImpressionsTracker = Impressions.FrameBoundsImpressionsTracker
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local usePreferredTextSizeLineBudget = require(parent.SduiSharedUtilities).usePreferredTextSizeLineBudget

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local getImpressionsTag = require(ServerDrivenUi.Analytics.getImpressionsTag)
local sendLegacyGameImpressionsForSdui = require(ServerDrivenUi.Analytics.sendLegacyGameImpressionsForSdui)
local reportUnifiedLoggingImpressions = SduiCoreSystem.reportUnifiedLoggingImpressions
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiCollectionAnalyticsBuilder = SduiCoreSystem.SduiCollectionAnalyticsBuilder
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local SduiCollectionItem = require(ServerDrivenUi.Content.Collections.SduiCollectionItem)
local SduiCollectionGridRevealRows = require(ServerDrivenUi.Content.Collections.SduiCollectionGridRevealRows)
local getViewportAutoplayAnchorTileTag = require(parent.VideoUtils).getViewportAutoplayAnchorTileTag
local ViewportAutoplayGridCellTag = require(parent.VideoUtils).ViewportAutoplayGridCellTag
local combineReactTags = require(parent.RoactUtils).combineReactTags
local useCollectionAnalyticsContext = require(parent.SduiSharedContent).useCollectionAnalyticsContext
local createGameDwellObserver = require(parent.DiscoveryAnalytics).Dwell.createGameDwellObserver

local FFlagLuaAppLayoutParamsInContext = require(parent.SharedFlags).FFlagLuaAppLayoutParamsInContext
local FFlagLuaAppCompositionAlways = require(parent.SharedFlags).FFlagLuaAppCompositionAlways
local FFlagSduiFixSearchTelemetry = require(parent.SharedFlags).FFlagSduiFixSearchTelemetry
local FFlagSduiPreferredTextSizeLineBudgets = require(parent.SharedFlags).FFlagSduiPreferredTextSizeLineBudgets
local FFlagSduiCollectionGridRevealRows = require(parent.SharedFlags).FFlagSduiCollectionGridRevealRows
local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview
local FFlagLuaAppSduiFullBleedHero = require(parent.SharedFlags).FFlagLuaAppSduiFullBleedHero
local FFlagLuaAppSduiGameDwell = require(parent.SharedFlags).FFlagLuaAppSduiGameDwell
local FFlagLuaAppSduiGameDwellDeferSend = require(parent.SharedFlags).FFlagLuaAppSduiGameDwellDeferSend

local function cellSizeFromSpan(spanOverride, p: number, p2: number): UDim2 -- 1 equivalent call inferred from this helper
	local colSpan = spanOverride.colSpan or 1
	local rowSpan = spanOverride.rowSpan or 1
	return UDim2.new(colSpan, p * (colSpan - 1), rowSpan, p2 * (rowSpan - 1))
end

local v = {}

local function SduiCollectionGrid(props)
	local v2 = FFlagLuaAppCompositionAlways or props.appCompositionEnabled or props.sduiContext.appCompositionEnabled

	local layoutOrder = props.layoutOrder
	local sduiContext = props.sduiContext

	local items = React.useMemo(function()
		if props.items == nil then
			return v
		end
		for _, item in props.items do
			if props.itemTemplateKey and item.templateKey == nil then
				item.templateKey = props.itemTemplateKey
			end
		end

		return props.items
	end, { props.items, props.itemTemplateKey })

	local state, setState = React.useState(nil)
	local ref = React.useRef(nil)
	ref.current = state

	local v3
	if not FFlagLuaAppCompositionAlways then
		if FFlagLuaAppLayoutParamsInContext then
			local callback = React.useCallback(function(p)
				return sduiContext.getPageLayoutConfig(props.collectionItemSize)(p)
			end, { props.collectionItemSize, sduiContext.getPageLayoutConfig })
			v3 = SignalsReact.useSignalState(callback)
		else
			v3 = useCollectionLayoutParams(
				props.collectionItemSize or CollectionItemSize.Small,
				state,
				false,
				if props.layoutOverrides then Cryo.Dictionary.join(props.layoutOverrides, {
					overrideLoadMoreThreshold = math.huge,
					sideMargin = props.pageSideMargin,
				}) else { overrideLoadMoreThreshold = math.huge, sideMargin = props.pageSideMargin }
			)
		end
	end
	local count = 0
	if items then
		for _, item in items do
			if not item.isBlank then
				count += 1
			end
		end
	end
	local collectionLayout = useCollectionLayout(props.collectionItemSize)
	local itemsPerRow = collectionLayout.itemsPerRow

	local itemsPerRow2 = if v2 then itemsPerRow else v3.numColumns

	local v4 = if v2 then collectionLayout.gutter else v3 and v3.columnGap or 0

	local v5 = if v2 then collectionLayout.verticalGap else v3 and v3.verticalPadding or 0

	local analyticsField = findAnalyticsField("componentType", props.analyticsContext.analyticsData or v)
		or SduiBuilder.getComponentType(props.componentConfig, sduiContext)

	local parentAnalyticsContext, v6 = useCollectionAnalyticsContext(
		props.analyticsContext,
		analyticsField,
		itemsPerRow2,
		count,
		sduiContext,
		props.startRow,
		props.componentConfig.__isClientBinding
	)

	local ref2 = React.useRef({})

	local scrollViewPositionChangedSignal, fn = useCollectionImpressionsSignal(props.scrollViewPositionChangedSignal)

	local onViewableItemsChanged = React.useCallback(function(_: number, _: number)
		if props.onCollectionViewabilityChanged then
			props.onCollectionViewabilityChanged()
		end

		if fn then
			fn()
		end
	end, { fn, props.onCollectionViewabilityChanged })

	local impressionsTag = props.impressionsTag
		or getImpressionsTag(props.index, v6.current, sduiContext, props.debugName)

	local gameDwellObserver
	if FFlagLuaAppSduiGameDwell then
		local current = v6.current
		local dwellLoggingEnabled = props.dwellLoggingEnabled == true
		gameDwellObserver = React.useMemo(
			function()
				if dwellLoggingEnabled then
					return (createGameDwellObserver({
						pageContext = sduiContext.routeName or sduiContext.appPage,
						getCollectionData = function()
							return v6.current
						end,
						getItemData = function(key: number)
							return ref2.current[key]
						end,
						collectionItemSize = props.collectionItemSize,
						scrollViewPositionChangedSignal =
							if FFlagLuaAppSduiGameDwellDeferSend then props.scrollViewPositionChangedSignal else nil,
					}))
				end
				return nil
			end,
			{
				dwellLoggingEnabled,
				sduiContext.routeName,
				sduiContext.appPage,
				v6,
				ref2,
				props.collectionItemSize,
				if FFlagLuaAppSduiGameDwellDeferSend then props.scrollViewPositionChangedSignal else nil,
				if current then current.collectionId else nil,
				if current then current.collectionPosition else nil,
				if current then current.collectionComponentType else nil,
				if current then current.itemsPerRow else nil,
				if current then current.startRowNumber else nil,
			}
		)
	end

	local callback = React.useCallback(
		function(list)
			if items == nil or #items == 0 then
				if list and #list > 0 then
					local stringifyValue
					if parentAnalyticsContext then
						stringifyValue = SduiParseHelpers.stringifyValue(parentAnalyticsContext.analyticsData)
					end

					sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToLogImpressions, {
						componentType = "CollectionGrid",
						name = impressionsTag,
						message = `Failed to log impressions. No configs. indexes: {table.concat(list, ",")} analytics: {stringifyValue}`,
					}, sduiContext.appPage)
				end
				return
			end
			assert(items, "itemConfigs must exist")

			if
				(props.impressionEventName or not v6.current or v6.current.contentType ~= "Game")
				and not props.sendGameImpressions
			then
				reportUnifiedLoggingImpressions(
					sduiContext,
					list,
					ref2.current,
					v6.current,
					props.startRow,
					props.impressionEventName,
					props.skipItemImpressionsLog,
					impressionsTag
				)
			else
				if v6.current and v6.current.contentType == "Game" then
					sendLegacyGameImpressionsForSdui(
						list,
						ref2.current,
						items,
						parentAnalyticsContext,
						v6.current,
						props.startRow,
						sduiContext,
						props.sendGameImpressions,
						v6.current.itemsPerRow,
						impressionsTag
					)
				end

				reportUnifiedLoggingImpressions(
					sduiContext,
					list,
					ref2.current,
					v6.current
				)
			end
		end,
		{
			items,
			props.startRow,
			sduiContext,
			v6,
			ref2,
			parentAnalyticsContext,
			props.sendGameImpressions,
			impressionsTag,
			props.impressionEventName,
			props.skipItemImpressionsLog,
		}
	)

	React.useLayoutEffect(function()
		if props.setLogImpressions then
			props.setLogImpressions(callback)
		end
	end, { callback, props.setLogImpressions })

	local tokens = useTokens()
	local scale = tokens.Config.UI.Scale
	local preferredTextSizeLineBudget
	if FFlagSduiPreferredTextSizeLineBudgets then
		preferredTextSizeLineBudget = usePreferredTextSizeLineBudget(props.preferredTextSizeLineCount)
	end
	local getItemHeight = React.useCallback(
		function(x: number)
			local sum = x * props.itemHeightFromWidth.Scale
				+ props.itemHeightFromWidth.Offset * scale
				+ (preferredTextSizeLineBudget or 0)
			if FFlagLuaAppSduiFullBleedHero and props.maxItemHeight then
				return math.min(sum, props.maxItemHeight * scale)
			end
			return sum
		end,
		{
			props.itemHeightFromWidth,
			scale,
			if FFlagSduiPreferredTextSizeLineBudgets then preferredTextSizeLineBudget else nil,
			if FFlagLuaAppSduiFullBleedHero then props.maxItemHeight else nil,
		}
	)

	local renderItem = React.useCallback(
		function(props2, key: number, size, _: number?)
			local viewportAutoplayAnchorTileTag
			if FFlagLuaAppSduiSearchResultsVideoPreview and sduiContext.videoPlaybackContext then
				viewportAutoplayAnchorTileTag = getViewportAutoplayAnchorTileTag(key)
			end

			if props2 and props2.isBlank then
				return React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = key,
					[React.Tag] =
						if FFlagLuaAppSduiSearchResultsVideoPreview then viewportAutoplayAnchorTileTag else nil,
				}), "blank"
			end

			if not props2 then
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilItem, {
					componentType = "CollectionGrid",
					name = impressionsTag,
					message = `Nil item in SduiCollectionGrid.renderItem at index {key}`,
				}, sduiContext.appPage)
				return React.createElement(React.Fragment), "nil"
			end

			local analyticsField = findAnalyticsField("componentType", props2.analyticsData or v)
				or SduiBuilder.getComponentType(props2, sduiContext)

			if not analyticsField then
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilComponentType, {
					componentType = "CollectionGrid",
					name = impressionsTag,
					message = `Nil componentType in CollectionGrid.renderItem at index {key}`,
				}, sduiContext.appPage)
				return React.createElement(React.Fragment), "nil"
			end

			local localAnalyticsData = {
				itemPosition = key,
				itemComponentType = analyticsField,
				componentType = analyticsField,
				topicContentsIndex = props2.realIndex,
				topicDataPosition = if FFlagSduiFixSearchTelemetry then props2.realIndex else nil,
			}

			ref2.current[key] = SduiCollectionAnalyticsBuilder.buildAndValidateItemAnalyticsData(
				sduiContext,
				props2.analyticsData,
				nil,
				localAnalyticsData,
				analyticsField,
				nil,
				if FFlagSduiErrorPaths then props2.errorContext else nil
			)

			local ViewportAutoplayGridCellTag2
			if FFlagLuaAppSduiSearchResultsVideoPreview and sduiContext.videoPlaybackContext then
				ViewportAutoplayGridCellTag2 = ViewportAutoplayGridCellTag
			end

			local colSpan
			if
				FFlagLuaAppSduiSearchResultsVideoPreview
				and ViewportAutoplayGridCellTag2
				and props2.spanOverride
				and (props2.spanOverride.colSpan or 1) > 1
			then
				colSpan = props2.spanOverride.colSpan
			end

			local sduiComponentWrapper = getSduiComponentWrapper(props2)
			local element = React.createElement(sduiComponentWrapper, {
				componentConfig = props2,
				sduiContext = sduiContext,
				parentAnalyticsContext = if props2.__isClientBinding then nil else parentAnalyticsContext,
				extraLocalProps = {
					scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
					verticalScrollingFrameRef = props.verticalScrollingFrameRef,
					index = key,
					selectionOrder = if not props.disableSelectionOrder and props.selectionOrderBase
						then props.selectionOrderBase + key
						else nil,

					alignmentType = if props2.spanOverride ~= nil then props2.spanOverride.alignmentType else nil,
					cellVerticalPadding = if props2.spanOverride ~= nil then v5 else nil,
				},
				debugName = `{analyticsField}_{key}`,
				localAnalyticsData = localAnalyticsData,
			})

			return React.createElement(
				SduiCollectionItem,
				{
					index = key,
					impressionsTag = impressionsTag,
					size = size,
					zIndex = -key,
					innerWrapperSize =
						if props2.spanOverride ~= nil then cellSizeFromSpan(props2.spanOverride, v4, v5) else nil, -- inferred equivalent call

					tag = if FFlagLuaAppSduiSearchResultsVideoPreview
						then combineReactTags(viewportAutoplayAnchorTileTag, ViewportAutoplayGridCellTag2)
						else nil,

					autoplayColSpan = if FFlagLuaAppSduiSearchResultsVideoPreview then colSpan else nil,
					autoplayCellHorizontalPadding =
						if FFlagLuaAppSduiSearchResultsVideoPreview and colSpan then v4 else nil,
				},
				{ Item = element }
			), analyticsField or "unknown"
		end,
		{
			sduiContext,
			props.analyticsContext,
			props.scrollViewPositionChangedSignal,
			props.verticalScrollingFrameRef,
			parentAnalyticsContext,
			impressionsTag,
			props.index,
			props.disableSelectionOrder,
			props.selectionOrderBase,
			v4,
			v5,
			if FFlagLuaAppSduiSearchResultsVideoPreview then sduiContext.videoPlaybackContext else nil,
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

	local headerComponent = React.useMemo(function()
		if props.headerComponent then
			return React.cloneElement(props.headerComponent, {
				parentAnalyticsContext = parentAnalyticsContext,
			})
		end
		return nil
	end, { parentAnalyticsContext, props.headerComponent })

	local focusNavActions = React.useMemo(function()
		if props.focusNavActionsComponent then
			return React.cloneElement(props.focusNavActionsComponent, {
				parentAnalyticsContext = parentAnalyticsContext,
				extraLocalProps = { guiObject = state },
			})
		end
		return nil
	end, { parentAnalyticsContext, props.focusNavActionsComponent, state })

	local gridProps = {
		collectionItemSize = if v2 then props.collectionItemSize else nil,
		verticalScrollingFrameRef = props.verticalScrollingFrameRef,
		containerRef = setState,
		getItemHeight = getItemHeight,
		items = items,
		renderItem = renderItem,
		numColumns = if v2 then nil else v3.numColumns,
		columnGap = if v2 then nil else v3.columnGap,
		sideMargin = if v2 then nil else v3.sideMargin,
		onViewableItemsChanged = onViewableItemsChanged,
		LayoutOrder = layoutOrder,
		verticalPadding = if v2 then nil else v3.verticalPadding,
		disableRelativeGap = true,
		headerComponent = headerComponent,
		testId = if props.testId then props.testId else "--sdui-collection-grid",
		onReachedThresholdFromEnd = props.onReachedThresholdFromEnd,
		thresholdRowsFromBottom = props.thresholdRowsFromBottom,
		maxNumRows = props.maxNumRows,
	}

	return React.createElement(
		React.Fragment,
		nil,
		Cryo.Dictionary.join(elements or v, {
			CollectionGrid = if FFlagSduiCollectionGridRevealRows and (props.initialFeedVisibleRows ~= nil or props.visibleRowsPerReveal ~= nil) and props.setDisplayedRowCount ~= nil and props.revealRowsComponent ~= nil
				then React.createElement(SduiCollectionGridRevealRows, {
					gridProps = gridProps,
					sduiContext = props.sduiContext,
					analyticsContext = props.analyticsContext,
					itemCount = #items,
					itemsPerRow = itemsPerRow2,
					maxNumRows = props.maxNumRows,
					initialFeedVisibleRows = props.initialFeedVisibleRows,
					visibleRowsPerReveal = props.visibleRowsPerReveal,
					startRow = props.startRow,
					setDisplayedRowCount = props.setDisplayedRowCount,
					revealRowsComponent = props.revealRowsComponent,
					containerFrame = state,
					setContainerFrame = setState,
				})
				else React.createElement(CollectionGrid, gridProps),
			ImpressionDetector = if props.disableImpressionsDetector
				then nil
				else React.createElement(WaitForPropWrapper, {
					waitForProp = props.startRow,
					maxUpdatesToDelay = props.numUpdatesToDelayImpressions,
					wrappedComponent = if props.shouldUseFrameBoundsForImpressions
						then React.createElement(FrameBoundsImpressionsTracker, {
							parentRef = ref,
							pageContext = sduiContext.routeName or sduiContext.appPage,
							impressionsTag = impressionsTag,
							scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
							sendImpressions = callback,
							dataUpdatedTimestamp = props.sduiContext.dataUpdatedTimestamp,
							visibilityObserver = if FFlagLuaAppSduiGameDwell then gameDwellObserver else nil,
						})
						else React.createElement(ScreenSizeImpressionsTracker, {
							parentRef = ref,
							pageContext = sduiContext.routeName or sduiContext.appPage,
							impressionsTag = impressionsTag,
							scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
							sendImpressions = callback,
							dataUpdatedTimestamp = props.sduiContext.dataUpdatedTimestamp,
							visibilityObserver = if FFlagLuaAppSduiGameDwell then gameDwellObserver else nil,
						}),
				}),
			FocusNavActions = focusNavActions,
		})
	)
end

return React.memo(SduiCollectionGrid)