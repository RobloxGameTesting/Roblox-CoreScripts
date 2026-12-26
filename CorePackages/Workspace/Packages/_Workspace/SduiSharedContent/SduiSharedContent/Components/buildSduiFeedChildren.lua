local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local SduiFeedItem = require(parent.SduiSharedUtilities).SduiFeedItem
local getSpacingAfterFeedItem = require(parent.SduiSharedUtilities).getSpacingAfterFeedItem
local SduiVerticalFeedRules = require(parent.SduiSharedUtilities).SduiVerticalFeedRules

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiCollectionGridRevealRows = SharedFlags.FFlagSduiCollectionGridRevealRows
local FFlagAppPageShellScrollToTopFocus = SharedFlags.FFlagAppPageShellScrollToTopFocus
local FFlagSduiIndividualFeedItemSpacing = SharedFlags.FFlagSduiIndividualFeedItemSpacing
local FFlagSduiSamePoolFeedItemSpacing = SharedFlags.FFlagSduiSamePoolFeedItemSpacing

local SORT_INDEX_SELECTION_ORDER_MULTIPLIER = DiscoveryTypes.Constants.SORT_INDEX_SELECTION_ORDER_MULTIPLIER

local v = {}

local function buildSduiFeedChildren(props)
	local children = {}
	local sduiContext = props.sduiContext

	local startRow = props.extraLocalProps and props.extraLocalProps.startRow
	local startRow2 = if typeof(startRow) == "number" then startRow else 1

	local maxConfigs = props.maxConfigs
	local gapBetweenFeedItems = if FFlagSduiIndividualFeedItemSpacing then props.gapBetweenFeedItems else nil
	local gapAfterFirstFeedItem = if FFlagSduiIndividualFeedItemSpacing then props.gapAfterFirstFeedItem else nil

	for index, componentConfig in props.configs do
		if maxConfigs ~= nil and index > maxConfigs then
			break
		end

		local childComponentType = SduiVerticalFeedRules.getChildComponentType(componentConfig, sduiContext)

		if not childComponentType then
			SduiVerticalFeedRules.reportChildWithoutComponentType(
				sduiContext,
				props.componentType,
				props.debugName,
				index,
				componentConfig
			)
		else
			local childKey = SduiVerticalFeedRules.getChildKey(props.componentType, index, childComponentType)
			local sduiComponentWrapper = getSduiComponentWrapper(componentConfig)

			local childLocalAnalyticsData = SduiVerticalFeedRules.getChildLocalAnalyticsData(index, childComponentType)

			local _extraLocalProps = props.extraLocalProps

			local startRowGetter = componentConfig.startRowGetter
			local extraLocalPropSignals = if startRowGetter ~= nil then { startRow = startRowGetter } else nil

			local startRow3 = if startRowGetter ~= nil then Cryo.None else startRow2 + index - 1
			local joined = Cryo.Dictionary.join(props.extraLocalProps or v, {
				startRow = startRow3,
				setDisplayedRowCount =
					if FFlagSduiCollectionGridRevealRows then componentConfig.setDisplayedRowCount else nil,
			})

			local joined2 = Cryo.Dictionary.join(joined, { index = index })

			if FFlagAppPageShellScrollToTopFocus and props.selectionOrderBase ~= nil then
				joined2 = Cryo.Dictionary.join(joined2, {
					selectionOrderBase = props.selectionOrderBase + index * SORT_INDEX_SELECTION_ORDER_MULTIPLIER,
				})
			end

			local element = React.createElement(sduiComponentWrapper, {
				debugName = SduiVerticalFeedRules.getChildDebugName(childKey, props.impressionsTag),
				componentConfig = componentConfig,
				sduiContext = sduiContext,
				localAnalyticsData = childLocalAnalyticsData,
				extraLocalProps = joined2,
				extraLocalPropSignals = extraLocalPropSignals,
			})

			local childLayoutOrder = SduiVerticalFeedRules.getChildLayoutOrder(componentConfig, index)
			local childZIndex = SduiVerticalFeedRules.getChildZIndex(componentConfig, index)

			local index2 = if props.negateImpressionIndex then -index else index

			local scaledChildLayoutOrder
			if FFlagSduiIndividualFeedItemSpacing then
				scaledChildLayoutOrder = childLayoutOrder * 2
				local spacingAfterFeedItem = getSpacingAfterFeedItem(
					gapBetweenFeedItems,
					index,
					gapAfterFirstFeedItem,
					if FFlagSduiSamePoolFeedItemSpacing then props.samePoolFeedItemGap else nil,
					if FFlagSduiSamePoolFeedItemSpacing then props.configs[index + 1] else nil
				)

				if spacingAfterFeedItem ~= nil and spacingAfterFeedItem > 0 then
					children[`{childKey}_GapAfter`] = React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, spacingAfterFeedItem),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = scaledChildLayoutOrder + 1,
					})
				end
			end

			children[childKey] = React.createElement(SduiFeedItem, {
				layoutOrder = if FFlagSduiIndividualFeedItemSpacing then scaledChildLayoutOrder else childLayoutOrder,
				zIndex = childZIndex,
				index = index2,
				impressionsTag = props.impressionsTag,
				selectionBehaviorLeft = props.selectionBehaviorLeft,
				selectionBehaviorRight = props.selectionBehaviorRight,
				defaultFocusRef =
					if FFlagAppPageShellScrollToTopFocus and index == 1 then props.defaultFocusRef else nil,
			}, { Item = element })
		end
	end
	return children
end

return buildSduiFeedChildren