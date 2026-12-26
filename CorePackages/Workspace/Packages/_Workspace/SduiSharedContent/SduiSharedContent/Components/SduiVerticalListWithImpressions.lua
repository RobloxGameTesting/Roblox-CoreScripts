local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)

local Impressions = require(parent.Impressions)
local FrameBoundsImpressionsTracker = Impressions.FrameBoundsImpressionsTracker
local ImpressionsTagUtility = Impressions.ImpressionsTagUtility

local UnifiedLogging = require(parent.UnifiedLogging)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local reportUnifiedLoggingImpressions = SduiCoreSystem.reportUnifiedLoggingImpressions
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiCollectionAnalyticsBuilder = SduiCoreSystem.SduiCollectionAnalyticsBuilder
local SduiErrors = SduiCoreSystem.SduiErrors
local addSduiErrorContextFields = SduiCoreSystem.addSduiErrorContextFields

local SduiFeedContext = require(parent.SduiSharedUtilities).SduiFeedContext
local SduiView = require(script.Parent.SduiView)
local useCollectionAnalyticsContext = require(script.Parent.useCollectionAnalyticsContext)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppRespectClipAncestorImpressions = SharedFlags.FFlagLuaAppRespectClipAncestorImpressions
local FFlagSduiCarouselUseNestedImpressionsFeedContext = SharedFlags.FFlagSduiCarouselUseNestedImpressionsFeedContext

local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers

local v = table.freeze({})

local function ImpressionTaggedSduiItem(props)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if not props.impressionsTag then
			return
		end
		ImpressionsTagUtility.AddTag(ref, props.impressionsTag, props.index)
		return function()
			ImpressionsTagUtility.RemoveTag(ref, props.impressionsTag, props.index)
		end
	end, { props.impressionsTag, props.index })

	local ref2 = React.useCallback(function(current)
		ref.current = current
		if current and props.impressionsTag then
			ImpressionsTagUtility.AddTag(ref, props.impressionsTag, props.index)
		end
	end, { props.impressionsTag, props.index })

	local sduiComponentWrapper = getSduiComponentWrapper(props.item)

	return React.createElement("Frame", {
		ref = ref2,
		BackgroundTransparency = 1,
		LayoutOrder = props.index,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		Item = React.createElement(sduiComponentWrapper, {
			componentConfig = props.item,
			sduiContext = props.sduiContext,
			parentAnalyticsContext = if props.item.__isClientBinding then nil else props.collectionAnalyticsContext,
			extraLocalProps = {
				index = props.index,
				layoutOrder = props.index,
				scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
				verticalScrollingFrameRef = props.verticalScrollingFrameRef,
			},
			debugName = if props.debugName then `{props.debugName}.Item_{props.index}` else `Item_{props.index}`,
			localAnalyticsData = props.localAnalyticsData,
		}),
	})
end

local function resolveImpressionsTag(
	p,
	analyticsField,
	routeName: string?,
	name: string?,
	index: number,
	sduiContext
): string?
	local current = p.current
	if not current then
		sduiContext.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.GetImpressionsTagMissingCollectionData,
			{ name = name },
			sduiContext.appPage
		)
		return nil
	end

	local collectionComponentType = current.collectionComponentType
	if not collectionComponentType then
		sduiContext.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.GetImpressionsTagMissingCollectionComponentType,
			{ name = name },
			sduiContext.appPage
		)
		collectionComponentType = analyticsField
	end

	local collectionId = current.collectionId

	if collectionId == nil or collectionId == -1 then
		sduiContext.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.GetImpressionsTagMissingCollectionId,
			{ name = name },
			sduiContext.appPage
		)
		return nil
	end

	return `{name}_{collectionComponentType}_{routeName}_{collectionId}_{index}`
end

local function SduiVerticalListWithImpressions(props)
	local sduiContext = props.sduiContext
	local items = props.items or v
	local len = #items
	local sduiFeed = React.useContext(SduiFeedContext)

	local scrollViewPositionChangedSignal = sduiFeed.scrollViewPositionChangedSignal
		or props.scrollViewPositionChangedSignal
	local verticalScrollingFrameRef = sduiFeed.verticalScrollingFrameRef or props.verticalScrollingFrameRef

	local ref = React.useRef(nil)

	local impressionsParentScrollingFrameRef = (if FFlagSduiCarouselUseNestedImpressionsFeedContext then sduiFeed.impressionsParentScrollingFrameRef else nil)
		or ref

	local analyticsField = findAnalyticsField("componentType", props.analyticsContext.analyticsData or v)
		or SduiBuilder.getComponentType(props.componentConfig, sduiContext)

	local collectionAnalyticsContext, v2 = useCollectionAnalyticsContext(
		props.analyticsContext,
		analyticsField,
		1,
		len,
		sduiContext,
		props.startRow,
		props.componentConfig.__isClientBinding
	)

	local ref2 = React.useRef({})

	local routeName = sduiContext.routeName or sduiContext.appPage
	local index = props.index or 0

	local impressionsTag = resolveImpressionsTag(
		v2,
		analyticsField,
		routeName,
		props.debugName,
		index,
		sduiContext
	)

	local sendImpressions = React.useCallback(
		function(list)
			if #items == 0 then
				if list and #list > 0 then
					local stringifyValue
					if collectionAnalyticsContext then
						stringifyValue = SduiParseHelpers.stringifyValue(collectionAnalyticsContext.analyticsData)
					end

					sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToLogImpressions, {
						componentType = analyticsField,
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
				v2.current,
				props.startRow,
				props.impressionEventName,
				props.skipItemImpressionsLog,
				impressionsTag
			)
		end,
		{
			items,
			sduiContext,
			ref2,
			v2,
			collectionAnalyticsContext,
			analyticsField,
			impressionsTag,
			props.startRow,
			props.impressionEventName,
			props.skipItemImpressionsLog,
		}
	)

	local children = React.useMemo(
		function()
			local children = {}

			local current = {}
			for itemPosition, item in items do
				if not item then
					sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilItem, {
						componentType = analyticsField,
						name = impressionsTag,
						message = `Nil item in SduiVerticalListWithImpressions at index {itemPosition}`,
					}, sduiContext.appPage)
				else
					local analyticsField2 = findAnalyticsField("componentType", item.analyticsData or v)
						or SduiBuilder.getComponentType(item, sduiContext)

					if analyticsField2 then
						local localAnalyticsData = {
							itemPosition = itemPosition,
							itemComponentType = analyticsField2,
							componentType = analyticsField2,
						}

						current[itemPosition] = SduiCollectionAnalyticsBuilder.buildAndValidateItemAnalyticsData(
							sduiContext,
							item.analyticsData,
							nil,
							localAnalyticsData,
							analyticsField2,
							nil,
							if FFlagSduiErrorPaths then item.errorContext else nil
						)

						children[`Item_{itemPosition}`] = React.createElement(ImpressionTaggedSduiItem, {
							item = item,
							index = itemPosition,
							debugName = props.debugName,
							impressionsTag = impressionsTag,
							sduiContext = sduiContext,
							collectionAnalyticsContext = collectionAnalyticsContext,
							localAnalyticsData = localAnalyticsData,
							scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
							verticalScrollingFrameRef = verticalScrollingFrameRef,
						})
					else
						local v3 = {
							componentType = analyticsField,
							name = impressionsTag,
							message = `Nil componentType in SduiVerticalListWithImpressions at index {itemPosition}`,
						}
						if FFlagSduiErrorPaths then
							addSduiErrorContextFields(v3, item.errorContext)
						end
						sduiContext.dependencies.logger.reportError(
							SduiErrors.SduiErrorType.NilComponentType,
							v3,
							sduiContext.appPage
						)
					end
				end
			end

			ref2.current = current
			return children
		end,
		{
			items,
			sduiContext,
			collectionAnalyticsContext,
			analyticsField,
			scrollViewPositionChangedSignal,
			verticalScrollingFrameRef,
			impressionsTag,
			props.debugName,
		}
	)

	local content

	if props.view then
		local sduiComponentWrapper = getSduiComponentWrapper(props.view)
		content = React.createElement(sduiComponentWrapper, {
			componentConfig = props.view,
			sduiContext = sduiContext,
			parentAnalyticsContext = if props.view.__isClientBinding then nil else collectionAnalyticsContext,
			debugName = if props.debugName then `{props.debugName}.View` else "View",
			extraLocalProps = {
				containerRef = ref,
				children = children,
				layoutOrder = props.layoutOrder,
			},
		})
	else
		content = React.createElement(SduiView, {
			containerRef = ref,
			layoutOrder = props.layoutOrder,
		}, children)
	end

	return React.createElement(React.Fragment, nil, {
		Content = content,
		ImpressionDetector = if impressionsTag
			then React.createElement(FrameBoundsImpressionsTracker, {
				parentRef = impressionsParentScrollingFrameRef,
				pageContext = routeName,
				impressionsTag = impressionsTag,
				scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
				sendImpressions = sendImpressions,
				dataUpdatedTimestamp = sduiContext.dataUpdatedTimestamp,
				respectClipAncestors =
					if FFlagLuaAppRespectClipAncestorImpressions then props.respectClipAncestors else nil,
			})
			else nil,
	})
end

return React.memo(SduiVerticalListWithImpressions)