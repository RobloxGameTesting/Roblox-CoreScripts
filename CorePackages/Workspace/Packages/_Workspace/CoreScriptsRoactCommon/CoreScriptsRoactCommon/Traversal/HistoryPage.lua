local GuiService = game:GetService("GuiService")

local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent

local AppCommonLib = require(parent.AppCommonLib)
local CollectionViews = require(parent.CollectionViews)
local Cryo = require(parent.Cryo)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Foundation = require(parent.Foundation)
local GameCollections = require(parent.GameCollections)
local Impressions = require(parent.Impressions)
local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactServiceTags = require(parent.RoactServiceTags)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local ViewportUtils = require(parent.ViewportUtils)
local SharedFlags = require(parent.SharedFlags)

local Constants = require(script.Parent.Constants)
local TraversalExperienceCard = require(script.Parent.TraversalExperienceCard)
local TraversalTelemetry = require(script.Parent.TraversalTelemetry)

local maxCardsPerRow = game:DefineFastInt("MaxTraversalHistoryCardsPerRow709", 6)
local FFlagTraversalHistoryDiscoveryTelemetry = SharedFlags.FFlagTraversalHistoryDiscoveryTelemetry
local FFlagTraversalExpPagePaddingFixes = require(script.Parent.Flags).FFlagTraversalExpPagePaddingFixes
local defineFastFlag = game:DefineFastFlag("TraversalUseDiscoveryCollectionViews", false)
local defineFastFlag2 = game:DefineFastFlag("TraversalUseXSmallCollectionItems", false)
local FFlagIntegrateTraversalHistoryInSideSheet = SharedFlags.FFlagIntegrateTraversalHistoryInSideSheet

local Signal = AppCommonLib.Signal
local CollectionLayoutCalculators = CollectionViews.CollectionLayoutCalculators
local CollectionItemSize = CollectionViews.CollectionViewTypes.CollectionItemSize
local gamePlayIntent = DiscoveryAnalytics.Events.gamePlayIntent
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local Text = Foundation.Text
local View = Foundation.View
local ScrollView = Foundation.ScrollView
local useTokens = Foundation.Hooks.useTokens
local SendGameImpressions = GameCollections.SendGameImpressions
local ImpressionsTrackerWithoutNavigation = Impressions.ImpressionsTrackerWithoutNavigation
local useViewportBounds = ViewportUtils.useViewportBounds
local useLocalization = Localization.Hooks.useLocalization
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local RoactAnalytics = RoactServiceTags.RoactAnalytics
local useRoactService = RobloxAppHooks.useRoactService

local function getCardsPerRowAndCardWidth(data)
	local availableWidth = data.availableWidth
	local maxCardsPerRow = data.maxCardsPerRow
	local minCardWidth = data.minCardWidth
	local cardGap = data.cardGap or 0

	local rounded = math.floor((availableWidth + cardGap) / (minCardWidth + cardGap))

	local rounded2 = math.floor((availableWidth - cardGap * (rounded - 1)) / rounded)
	local rounded3 = math.floor((availableWidth - cardGap * (maxCardsPerRow - 1)) / maxCardsPerRow)
	if rounded < 1 then
		return 1, minCardWidth
	end
	if rounded2 < rounded3 then
		return maxCardsPerRow, rounded3
	end
	return rounded, rounded2
end

local function HistoryPage(props, ref)
	local roactService = useRoactService(AppEventIngestService)
	local roactService2 = useRoactService(RoactAnalytics)
	local tokens = useTokens()
	local localization = useLocalization({
		historyTitle = "CoreScripts.TopBar.Traversal.History",
		historyDescription = "CoreScripts.InGameMenu.Traversal.HistoryDescription",
	})

	local cardGap = if FFlagTraversalExpPagePaddingFixes then tokens.Gap.Large else tokens.Gap.Small
	local xLarge = tokens.Padding.XLarge
	local availableWidth, setAvailableWidth = React.useState(0)
	local v, width

	if defineFastFlag then
		local small
		if defineFastFlag2 and GuiService.ViewportDisplaySize == Enum.DisplaySize.Small then
			small = CollectionItemSize.XSmall
		else
			small = CollectionItemSize.Small
		end

		v = CollectionLayoutCalculators.calculateNumColumns(availableWidth, 0, cardGap, small, tokens)
		width = CollectionViews.calculateItemWidth(v, cardGap, 0, availableWidth, 0)
	else
		v, width = getCardsPerRowAndCardWidth({
			availableWidth = availableWidth,
			maxCardsPerRow = maxCardsPerRow,
			minCardWidth = tokens.Size.Size_2500,
			cardGap = cardGap,
		})
	end
	v = math.max(v, 1)
	local rounded = math.floor(#props.historyItems / v)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef({})
	local callback = React.useCallback(function(key, p)
		ref3.current[key] = p
	end, {})
	local ref4 = React.useRef(nil)
	local signal = React.useMemo(function()
		return Signal.new()
	end, {})

	local mapped = Cryo.List.map(props.historyItems, function(props2, key)
		return React.createElement(TraversalExperienceCard, {
			key = key,
			name = props2.name,
			image = props2.image,
			impressionIndex = key,
			impressionTag = Constants.CardImpressionTag,
			rating = props2.rating,
			onActivated = function()
				if not props.onCardItemActivated then
					return
				end
				TraversalTelemetry.sendHistoryPageExperienceTileClick({
					integration_id = "history_landing_game_tile",
					event_type = "click",
					destination_universe_id = tostring(props2.universeId),
					recency_pos = key,
				})

				if FFlagTraversalHistoryDiscoveryTelemetry then
					gamePlayIntent(roactService, DiscoveryAnalytics.Constants.Context.InExpHistoryTile, {
						placeId = tostring(props2.placeId),
						universeId = tostring(props2.universeId),
						sortEntryIndex = tostring(key),
					})
				end

				props.onCardItemActivated(props2.universeId)
			end,
			width = width,
			ref = function(p)
				callback(key, p)
			end,
		})
	end)

	local ref5 = React.useRef(false)
	React.useEffect(
		function()
			if ref5.current then
				return
			end
			if not ref2.current or not ref4.current or not props.onLoadMoreHistory then
				return
			end
			local product = ref2.current * rounded
			local current = ref2.current
			if product + current <= ref4.current.AbsoluteSize.Y then
				ref5.current = true
				local rounded2 = math.floor((ref4.current.AbsoluteSize.Y - product) / ref2.current)

				local product2 = math.max(rounded2, 1) * v
				props.onLoadMoreHistory(product2)
			end
		end,
		{
			props.onLoadMoreHistory,
			v,
			rounded,
		}
	)

	local viewPortBounds = useViewportBounds()
	local sendImpressions = React.useCallback(
		function(p)
			if FFlagTraversalHistoryDiscoveryTelemetry then
				local list = {}
				for uiIndex, historyItem in props.historyItems do
					if historyItem then
						table.insert(list, {
							placeId = tostring(historyItem.placeId),
							universeId = tostring(historyItem.universeId),
							uiIndex = uiIndex,
						})
					end
				end

				SendGameImpressions.sendFromTraversalHistoryPage(
					roactService,
					roactService2,
					p,
					list,
					v,
					rounded
				)
			end
		end,
		{
			props.historyItems,
			roactService2,
			v,
			roactService,
			rounded,
		}
	)

	local onActivated = React.useCallback(function()
		TraversalTelemetry.sendHistoryPageBackButtonClick({
			integration_id = "history_landing_back_button",
			event_type = "click",
		})

		props.onHistoryClose()
	end, { props.onHistoryClose })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X - 2 * xLarge
		setAvailableWidth(x)
		if ref3.current[1] then
			ref2.current = ref3.current[1].AbsoluteSize.Y
		end
	end, { xLarge })

	local onCanvasPositionChanged = React.useCallback(
		function(scrollingFrame)
			signal:fire()
			if not props.onLoadMoreHistory or not ref2.current then
				return
			end
			local y = scrollingFrame.CanvasPosition.Y
			local y2 = scrollingFrame.AbsoluteWindowSize.Y
			local y3 = scrollingFrame.AbsoluteCanvasSize.Y
			local current = ref2.current
			if y3 <= y + y2 + current then
				props.onLoadMoreHistory(v)
			end
		end,
		{
			props.onLoadMoreHistory,
			v,
			signal,
		}
	)

	local udim
	if FFlagTraversalExpPagePaddingFixes then
		udim = {
			left = UDim.new(0, xLarge),
			right = UDim.new(0, xLarge),
		}
	else
		udim = UDim.new(0, xLarge)
	end
	if FFlagIntegrateTraversalHistoryInSideSheet then
		udim = {
			left = UDim.new(0, xLarge),
			right = UDim.new(0, xLarge),
			top = UDim.new(0, tokens.Padding.Small),
		}
	end

	return React.createElement(View, {
		tag = "col auto-xy size-full-0",
		selectionGroup = {
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
		},
	}, {
		TopContainer = if FFlagIntegrateTraversalHistoryInSideSheet then nil
			elseif FFlagTraversalExpPagePaddingFixes then React.createElement(
				View,
				{ tag = "size-full-0 auto-y padding-x-small padding-bottom-large" },
				{
					ChevronButton = React.createElement(IconButton, {
						icon = IconName.ChevronLargeLeft,
						onActivated = onActivated,
						ref = ref,
					}),
				}
			)
			else React.createElement(IconButton, {
				icon = IconName.ChevronLargeLeft,
				onActivated = onActivated,
				ref = ref,
			}),
		Header = React.createElement(
			View,
			{
				tag = "col auto-y size-full-0 "
					.. (
						FFlagTraversalExpPagePaddingFixes and ""
						or "padding-left-medium padding-top-small padding-bottom-large"
					),
				padding = if FFlagTraversalExpPagePaddingFixes
					then {
						left = UDim.new(0, xLarge),
						bottom = UDim.new(0, tokens.Padding.XLarge),
					}
					else nil,
				LayoutOrder = 1,
			},
			{
				Title = not FFlagIntegrateTraversalHistoryInSideSheet and React.createElement(Text, {
					Text = localization.historyTitle,
					tag = "auto-xy text-heading-small text-truncate-split",
				}),
				Description = React.createElement(Text, {
					Text = localization.historyDescription,
					tag = "auto-xy text-body-large text-truncate-split",
				}),
			}
		),
		ScrollContent = React.createElement(
			ScrollView,
			{
				tag = "size-full shrink",
				padding = udim,
				layout = {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, cardGap),
					Wraps = true,
				},
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(0, 0, 0, 0),
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
				LayoutOrder = 2,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				onCanvasPositionChanged = onCanvasPositionChanged,
				scrollingFrameRef = ref4,
				selection = { Selectable = false },
				selectionGroup = false,
			},
			mapped
		),
		TraversalHistoryCardImpressionTracker = FFlagTraversalHistoryDiscoveryTelemetry
			and React.createElement(ImpressionsTrackerWithoutNavigation, {
				parentRef = ref4,
				impressionsTag = Constants.CardImpressionTag,
				scrollViewPositionChangedSignal = signal,
				sendImpressions = sendImpressions,
				viewPortBounds = viewPortBounds,
			}),
	})
end

return React.memo(React.forwardRef(HistoryPage))