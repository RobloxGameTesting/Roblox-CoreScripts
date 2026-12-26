local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths
local AppCommonLib = require(parent.AppCommonLib)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local UnifiedLogging = require(parent.UnifiedLogging)

local SendGameImpressions = require(parent.GameCollections).SendGameImpressions
local WaitForPropWrapper = require(parent.GameCollections).WaitForPropWrapper

local Impressions = require(parent.Impressions)
local ImpressionsTagUtility = Impressions.ImpressionsTagUtility
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getImpressionsTag = require(ServerDrivenUi.Analytics.getImpressionsTag)
local reportUnifiedLoggingImpressions = SduiCoreSystem.reportUnifiedLoggingImpressions
local SduiCollectionAnalyticsBuilder = SduiCoreSystem.SduiCollectionAnalyticsBuilder

local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiParsers = SduiCoreSystem.SduiParsers
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local v = {}

local function SduiSingleItemCollection(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local automaticSize = props.automaticSize
	local size = props.size
	local position = props.position

	local sduiContext = props.sduiContext
	local children = props.children

	local ref = React.useRef(nil)

	local ref2 = React.useRef({})

	local getCollectionData = React.useCallback(function()
		return ref.current
	end, { ref })

	local parentAnalyticsContext = React.useMemo(
		function()
			if props.componentConfig.__isClientBinding then
				props.analyticsContext.getCollectionData = getCollectionData
			end
			return Cryo.Dictionary.join(props.analyticsContext or v, {
				getCollectionData = getCollectionData,
			})
		end,
		{
			getCollectionData,
			props.analyticsContext,
			props.componentConfig.__isClientBinding,
		}
	)

	ref.current = React.useMemo(
		function()
			local analyticsField = findAnalyticsField(
				"componentType",
				props.analyticsContext.analyticsData or v
			) or SduiBuilder.getComponentType(props.componentConfig, sduiContext)

			return SduiCollectionAnalyticsBuilder.buildAndValidateCollectionAnalyticsData(
				sduiContext,
				props.analyticsContext.ancestorAnalyticsData,
				props.analyticsContext.analyticsData,
				analyticsField,
				1,
				1,
				nil,
				`SingleItemCollection_{props.index}`,
				props.startRow
			)
		end,
		{
			sduiContext,
			props.analyticsContext,
			props.componentConfig,
			props.index,
			props.startRow,
		}
	)

	local impressionsTag = getImpressionsTag(props.index, ref.current, sduiContext, props.debugName)

	local ref3 = React.useRef(nil)
	React.useEffect(function()
		ImpressionsTagUtility.AddTag(ref3, impressionsTag, 1)
		return function()
			ImpressionsTagUtility.RemoveTag(ref3, impressionsTag, 1)
		end
	end, { ref3, impressionsTag })

	local sendImpressions = React.useCallback(
		function(p)
			if props.item == nil then
				return
			end
			assert(props.item, "props.item must exist")

			if props.impressionEventName or not ref.current or ref.current.contentType ~= "Game" then
				reportUnifiedLoggingImpressions(
					sduiContext,
					p,
					ref2.current,
					ref.current,
					props.startRow,
					props.impressionEventName,
					props.skipItemImpressionsLog,
					impressionsTag
				)
			else
				if
					ref.current
					and (ref.current.contentType == "HeroUnit" or ref.current.contentType == "Game")
					and props.item.analyticsData
					and props.item.analyticsData.universeId ~= nil
				then
					local list = {}
					for _, v2 in ref2.current or v do
						local joined = Cryo.Dictionary.join(v2, {
							isSponsored = SduiParsers.safeParseBoolean(
								v2.adFlag,
								sduiContext,
								parentAnalyticsContext
							),
						})
						table.insert(list, joined)
					end
					SendGameImpressions.sendFromTopicContents(
						sduiContext.dependencies.eventIngest,
						sduiContext.dependencies.appAnalytics,
						p,
						list,
						sduiContext.appPage,
						tostring(ref.current.collectionId),
						props.index,
						props.startRow,
						nil,
						nil,
						1,
						false,
						"HeroUnit",
						nil
					)
				end

				reportUnifiedLoggingImpressions(
					sduiContext,
					p,
					ref2.current,
					ref.current
				)
			end
		end,
		{
			props.item,
			props.index,
			props.startRow,
			sduiContext,
			ref,
			ref2,
			parentAnalyticsContext,
			props.impressionEventName,
			props.skipItemImpressionsLog,
			impressionsTag,
		}
	)

	local elements = React.useMemo(
		function()
			local elements = {}

			if props.children then
				for k, child in props.children do
					elements[k] = React.cloneElement(child, {
						parentAnalyticsContext = parentAnalyticsContext,
					})
				end
			end

			assert(elements, "result must exist")

			if props.item then
				local analyticsField = findAnalyticsField("componentType", props.item.analyticsData or v)
					or SduiBuilder.getComponentType(props.componentConfig, sduiContext)

				local debugName = `SingleItemCollection_{analyticsField}`

				local localAnalyticsData = {
					itemPosition = 1,
					itemComponentType = analyticsField,
				}

				ref2.current[1] = SduiCollectionAnalyticsBuilder.buildAndValidateItemAnalyticsData(
					sduiContext,
					props.item.analyticsData,
					nil,
					localAnalyticsData,
					analyticsField,
					nil,
					if FFlagSduiErrorPaths then props.item.errorContext else nil
				)

				local sduiComponentWrapper = getSduiComponentWrapper(props.item)

				elements[debugName] = React.createElement(sduiComponentWrapper, {
					componentConfig = props.item,
					sduiContext = sduiContext,
					parentAnalyticsContext = if props.item.__isClientBinding then nil else parentAnalyticsContext,
					extraLocalProps = {
						scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
						verticalScrollingFrameRef = props.verticalScrollingFrameRef,
						index = 1,
						pageSideMargin = props.pageSideMargin,
						selectionOrder = if not props.disableSelectionOrder then props.selectionOrderBase else nil,
					},
					debugName = debugName,
					localAnalyticsData = localAnalyticsData,
				})
			end
			return elements
		end,
		{
			props.item,
			props.scrollViewPositionChangedSignal,
			props.verticalScrollingFrameRef,
			ref,
			children,
			sduiContext,
			props.pageSideMargin,
			props.disableSelectionOrder,
			props.selectionOrderBase,
		}
	)

	local wrappedComponent = React.createElement(ScreenSizeImpressionsTracker, {
		parentRef = props.verticalScrollingFrameRef,
		pageContext = sduiContext.routeName or sduiContext.appPage,
		impressionsTag = impressionsTag,
		scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
		sendImpressions = sendImpressions,
		dataUpdatedTimestamp = props.sduiContext.dataUpdatedTimestamp,
	})

	return React.createElement(React.Fragment, nil, {
		Content = React.createElement("Frame", {
			ref = ref3,
			Position = position,
			Size = size or UDim2.new(1, 0, 0, 0),
			AutomaticSize = automaticSize or Enum.AutomaticSize.Y,
			LayoutOrder = layoutOrder,
			AnchorPoint = anchorPoint,
			BackgroundTransparency = 1,
			[React.Tag] = "data-testid=--sdui-single-item-collection",
		}, elements),

		ImpressionDetector = React.createElement(WaitForPropWrapper, {
			waitForProp = props.startRow,
			maxUpdatesToDelay = props.numUpdatesToDelayImpressions,
			wrappedComponent = wrappedComponent,
		}),
	})
end

return React.memo(SduiSingleItemCollection)