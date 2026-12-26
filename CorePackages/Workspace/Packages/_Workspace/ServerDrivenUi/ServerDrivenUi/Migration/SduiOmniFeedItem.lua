local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local ArgCheck = require(parent.ArgCheck)
local React = require(parent.React)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local OmniFeedPropsKey = DiscoveryTypes.OmniFeedPropsKey
local usePageSideMargin = require(parent.CollectionViews).usePageSideMargin
local AppPage = require(parent.RobloxAppEnums).AppPage

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local FIntLuaAppDelayImpressionsMaxUpdates = require(parent.SharedFlags).FIntLuaAppDelayImpressionsMaxUpdates
local FFlagLuaAppCompositionAlways = require(parent.SharedFlags).FFlagLuaAppCompositionAlways

local defineFastInt = game:DefineFastInt("SduiOmniFeedItemLogDelayMs", 500)
local duration = defineFastInt / 1000

local useSduiItemCollectionSignal = require(ServerDrivenUi.DataStore.useSduiItemCollectionSignal)

local function SduiOmniFeedItem(data)
	local appPage = data[OmniFeedPropsKey].appPage
	local feedItemStartRow = data[OmniFeedPropsKey].feedItemStartRow
	local verticalScrollingFrameRef = data[OmniFeedPropsKey].verticalScrollingFrameRef
	local scrollViewPositionChangedSignal = data[OmniFeedPropsKey].scrollViewPositionChangedSignal
	local sduiContext = data[OmniFeedPropsKey].sduiContext
	local selectionOrderBase = data[OmniFeedPropsKey].selectionOrderBase

	local appCompositionEnabled =
		if FFlagLuaAppCompositionAlways then true else data[OmniFeedPropsKey].appCompositionEnabled

	ArgCheck.assert(appPage ~= nil, "appPage must exist")
	ArgCheck.assert(data.topicId ~= nil, "topicId id must exist")
	ArgCheck.assert(data.sortIndex ~= nil, "sortIndex id must exist")

	local ref = React.useRef(false)
	React.useEffect(function()
		ref.current = true
		return function()
			ref.current = false
		end
	end, {})

	local pageSideMargin =
		if not FFlagLuaAppCompositionAlways then usePageSideMargin(verticalScrollingFrameRef.current) else nil

	local text = React.useMemo(function(): string?
		if appPage == AppPage.SearchPage and data.searchUuid then
			return `{appPage}_{data.searchUuid}`
		end

		return nil
	end, { appPage, data.searchUuid })
	local sduiItemCollectionSignal = useSduiItemCollectionSignal(appPage, data.topicId, data.sortIndex, text)

	local sduiConfig = sduiItemCollectionSignal and sduiItemCollectionSignal.sduiConfig or nil
	local localAnalyticsData = React.useMemo(function()
		return { collectionPosition = data.sortIndex }
	end, { data.sortIndex })
	local text2 = `SduiOmniFeedItem-{data.topicId}`

	local ref2 = React.useRef(sduiConfig)
	ref2.current = sduiConfig
	if sduiConfig == nil then
		task.delay(duration, function()
			if ref.current and ref2.current == nil then
				sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.NilComponentConfig, {
					name = text2,
					message = `Unable to render omni feed item for sdui. CollectionId: {data.topicId}`,
				}, sduiContext.appPage)
			end
		end)
	end

	local element = React.useMemo(
		function()
			if sduiConfig == nil then
				return nil
			end
			local sduiComponentWrapper = getSduiComponentWrapper(sduiConfig)
			return React.createElement(sduiComponentWrapper, {
				debugName = text2,
				componentConfig = sduiConfig,
				sduiContext = sduiContext,
				extraLocalProps = {
					scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
					verticalScrollingFrameRef = verticalScrollingFrameRef,
					index = data.sortIndex,
					collectionPosition = data.sortIndex,
					pageSideMargin = if appCompositionEnabled then nil else pageSideMargin,
					startRow = feedItemStartRow,
					numUpdatesToDelayImpressions = FIntLuaAppDelayImpressionsMaxUpdates,
					selectionOrderBase = selectionOrderBase,
					appCompositionEnabled = appCompositionEnabled,
				},
				localAnalyticsData = localAnalyticsData,
			})
		end,
		{
			sduiConfig,
			text2,
			localAnalyticsData,
			feedItemStartRow,
			pageSideMargin,
			data.topicId,
			data.sortIndex,
			scrollViewPositionChangedSignal,
			verticalScrollingFrameRef,
			sduiContext,
			selectionOrderBase,
		}
	)
	return element
end
return React.memo(SduiOmniFeedItem)