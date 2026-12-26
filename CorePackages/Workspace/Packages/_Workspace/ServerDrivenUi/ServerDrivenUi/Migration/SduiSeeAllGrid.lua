local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local ArgCheck = require(parent.ArgCheck)
local React = require(parent.React)
local tutils = require(parent.tutils)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiComponentType = SduiCoreSystem.SduiComponentType
local SduiConfigReducer = require(ServerDrivenUi.Rodux.SduiConfigReducer)
local SduiComponent = SduiCoreSystem.SduiComponent
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiParsers = SduiCoreSystem.SduiParsers
local useSduiContext = require(ServerDrivenUi.System.useSduiContext)
local useCollectionLayoutConfig = require(parent.CollectionViews).useCollectionLayoutConfig

local FIntLuaAppDelayImpressionsMaxUpdates = require(parent.SharedFlags).FIntLuaAppDelayImpressionsMaxUpdates
local FFlagLuaAppLayoutParamsInContext = require(parent.SharedFlags).FFlagLuaAppLayoutParamsInContext

local function SduiSeeAllGrid(data)
	local layoutOrder = data.layoutOrder

	local verticalScrollingFrameRef = data.verticalScrollingFrameRef
	local scrollViewPositionChangedSignal = data.scrollViewPositionChangedSignal

	ArgCheck.assert(data.collectionId ~= nil, "collectionId id must exist")
	ArgCheck.assert(data.collectionIndex ~= nil, "collectionIndex id must exist")

	local result = useSelector(function(p)
		local v = {}
		local entry = p.Personalization[SduiConfigReducer.key][data.appPage]
		if entry then
			for _, feedItemData in entry.itemCollections do
				local analyticsData = feedItemData.sduiConfig.analyticsData
				if tostring(data.collectionId) == tostring(analyticsData.collectionId) then
					v.feedItemData = feedItemData
					break
				end
			end
			v.templates = entry.rootConfig and entry.rootConfig.templates or nil
		end

		return v
	end, tutils.shallowEqual)

	local collectionLayoutConfig
	if FFlagLuaAppLayoutParamsInContext then
		collectionLayoutConfig = useCollectionLayoutConfig(data.contentFrame, 0)
	end

	local sduiContext = useSduiContext({
		appPage = data.appPage,
		templates = result.templates,
		dataUpdatedTimestamp = result.feedItemData and result.feedItemData.dataUpdatedTimestamp,
		pageLayoutConfig = if FFlagLuaAppLayoutParamsInContext then collectionLayoutConfig else nil,
	})

	local feedItemData = result.feedItemData

	local componentConfig = React.useMemo(function()
		if not feedItemData or not feedItemData.sduiConfig then
			sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilComponentConfig, {
				name = "SduiSeeAllGrid",
				message = `Missing component config client-driven SDUI grid for see-all. CollectionId: {data.collectionId}`,
			}, sduiContext.appPage)
			return nil
		end

		if not feedItemData.sduiConfig.props then
			sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.InvalidComponentConfig, {
				name = "SduiSeeAllGrid",
				message = `Missing props for component config for client-driven SDUI grid for see-all. CollectionId: {data.collectionId}`,
			}, sduiContext.appPage)
			return nil
		end

		local sduiConfig = feedItemData.sduiConfig

		local itemHeightFromWidth

		if sduiConfig.props.items and #sduiConfig.props.items > 0 and sduiConfig.props.itemHeightFromWidth == nil then
			local item = sduiConfig.props.items[1]
			if sduiConfig.props.itemTemplateKey and item.templateKey == nil then
				item.templateKey = sduiConfig.props.itemTemplateKey
			end
			local componentType = SduiBuilder.getComponentType(item, sduiContext)
			if not componentType then
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilComponentType, {
					name = "SduiSeeAllGrid",
					message = `Missing componentType for first item. CollectionId: {data.collectionId}`,
				}, sduiContext.appPage)
				return nil
			end

			local scale
			if item then
				local safeParseNumber = item.props
					and item.props.imageAspectRatio
					and SduiParsers.safeParseNumber(item.props.imageAspectRatio, sduiContext, {})
				if safeParseNumber and safeParseNumber > 0 then
					scale = 1 / safeParseNumber
				end
			end

			if not scale then
				if
					sduiConfig.props.collectionItemSize == "Medium"
					or sduiConfig.props.collectionItemSize == "Large"
				then
					scale = 0.5625
				else
					scale = 1
				end
			end

			local offset
			if item then
				local titleLines = item.props and item.props.titleLines or 1

				offset = titleLines * 20 + 20 + 8
			end
			itemHeightFromWidth = UDim.new(scale, offset)
		else
			itemHeightFromWidth = sduiConfig.props.itemHeightFromWidth
		end

		return {
			componentType = SduiComponentType.CollectionGrid,
			props = {
				items = sduiConfig.props.items,
				impressionEventName = sduiConfig.props.impressionEventName,
				skipItemImpressionsLog = sduiConfig.props.skipItemImpressionsLog,
				collectionItemSize = sduiConfig.props.collectionItemSize,
				itemTemplateKey = sduiConfig.props.itemTemplateKey,
				itemHeightFromWidth = itemHeightFromWidth,
			},
			analyticsData = sduiConfig.analyticsData,
		}
	end, { feedItemData and feedItemData.sduiConfig, sduiContext })

	local element = React.useMemo(
		function()
			if componentConfig == nil then
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilComponentConfig, {
					name = "SduiSeeAllGrid",
					message = `Unable to generate component config for client-driven SDUI grid for see-all. CollectionId: {data.collectionId}`,
				}, sduiContext.appPage)
				return nil
			end
			return React.createElement(SduiComponent, {
				debugName = "SeeAllGrid",
				componentConfig = componentConfig,
				sduiContext = sduiContext,
				extraLocalProps = {
					dataUpdatedTimestamp = feedItemData.dataUpdatedTimestamp,
					scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
					verticalScrollingFrameRef = verticalScrollingFrameRef,
					index = data.collectionIndex,
					collectionPosition = data.collectionIndex,
					pageSideMargin = 0,
					startRow = 1,

					numUpdatesToDelayImpressions = FIntLuaAppDelayImpressionsMaxUpdates,
					layoutOrder = layoutOrder,
					layoutOverrides = if FFlagLuaAppLayoutParamsInContext
						then nil
						else {
							sideMargin = 0,
							fractionalItemAmount = 0,
							overrideLoadMoreThreshold = math.huge,
						},
					disableImpressionsDetector = true,

					impressionsTag = data.impressionsTag,
					setLogImpressions = data.setLogImpressions,
					sendGameImpressions = data.sendGameImpressions,
					onCollectionViewabilityChanged = data.onCollectionViewabilityChanged,
				},
				localAnalyticsData = {
					collectionPosition = data.collectionIndex,
					seeAllFlag = 1,
				},
			})
		end,
		{
			componentConfig,
			layoutOrder,
			feedItemData and feedItemData.dataUpdatedTimestamp or nil,
			1,
			data.collectionId,
			data.collectionIndex,
			scrollViewPositionChangedSignal,
			verticalScrollingFrameRef,
			sduiContext,
			data.impressionsTag,
			data.setLogImpressions,
			data.sendGameImpressions,
			data.onCollectionViewabilityChanged,
		}
	)
	return element
end
return React.memo(SduiSeeAllGrid)