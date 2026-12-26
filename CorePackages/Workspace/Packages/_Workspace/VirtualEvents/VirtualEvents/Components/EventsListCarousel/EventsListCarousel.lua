local HttpService = game:GetService("HttpService")
local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local React = require(VirtualEvents.Parent.React)
local Responsive = require(VirtualEvents.Parent.Responsive)
local CollectionViews = require(VirtualEvents.Parent.CollectionViews)
local sortEventsByStartDate = require(VirtualEvents.Common.sortEventsByStartDate)
local useGetGameTileHeight = require(VirtualEvents.Parent.GameCollections).useGetGameTileHeight
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local Style = require(VirtualEvents.Parent.Style)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local useDesignTokens = Style.useDesignTokens

local Impressions = require(VirtualEvents.Parent.Impressions)
local FrameBoundsImpressionsTracker = Impressions.FrameBoundsImpressionsTracker

local CollectionCarousel = CollectionViews.CollectionCarousel
local useCollectionImpressionsSignal = CollectionViews.useCollectionImpressionsSignal
local DiscoveryEventErrorLogger = require(VirtualEvents.Parent.DiscoveryUtils).DiscoveryEventErrorLogger

local EventTile = require(script.Parent.EventTile)

local useCallback = React.useCallback
local useEffect = React.useEffect

local FFlagLuaAppSduiEventDetailsEnabled = require(VirtualEvents.Parent.SharedFlags).FFlagLuaAppSduiEventDetailsEnabled

return function(props)
	local textSizeOffset = useTextSizeOffset()
	local designTokens = useDesignTokens()
	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional

	local impressionsTag = React.useMemo(function()
		return `EventsListCarousel_{props.universeId}{HttpService:GenerateGUID()}`
	end, { props.universeId })

	local surface_200 = if props.peekViewFormat then designTokens.Color.Surface.Surface_200 else nil

	local renderItem = useCallback(
		function(event, layoutOrder: number, size: UDim2, _: number?)
			return React.createElement(EventTile, {
				Event = event,
				DefaultThumbnail = props.defaultThumbnail,
				backgroundStyle = surface_200,
				onJoinEvent = props.onJoinEvent,
				onRsvpChanged = props.onRsvpChanged,
				onTileActivated = props.onTileActivated,
				impressionsTag = impressionsTag,
				layoutOrder = layoutOrder,
				size = size,
				disableButtons = isDirectional,
				suppressRsvpReminderToastBecauseEventDetailsFocused = if FFlagLuaAppSduiEventDetailsEnabled
					then props.suppressRsvpReminderToastBecauseEventDetailsFocused
					else nil,
			}), event.id
		end,
		{
			props.defaultThumbnail,
			props.onJoinEvent,
			props.onRsvpChanged,
			props.onTileActivated,
			if FFlagLuaAppSduiEventDetailsEnabled
				then props.suppressRsvpReminderToastBecauseEventDetailsFocused
				else nil,

			impressionsTag,
			isDirectional,
			surface_200,
		}
	)

	local getItemHeight = useGetGameTileHeight(
		false,
		"Event",
		true,
		false,
		false,
		textSizeOffset,
		if not isDirectional then designTokens.Size.Size_700 + designTokens.Size.Size_200 else 0
	)

	local localization = useLocalization({ title = "Feature.VirtualEvents.EventsListTitle" })

	local items = sortEventsByStartDate(props.virtualEvents)
	local ref = React.useRef({})
	local sendImpressions = useCallback(
		function(items2)
			for _, item in items2 do
				local item2 = items[item]

				if item2 ~= nil then
					if not ref.current[item2.id] then
						ref.current[item2.id] = true
						props.onEventImpression(item2)
					end
				else
					DiscoveryEventErrorLogger.reportError(
						"EventsListCarouselNilViewedEvent",
						`Viewed event at index {item} was nil when sending Event Tile impressions with referral source {props.referralSource}`,
						{
							index = item,
							referralSource = props.referralSource,
						}
					)
				end
			end
		end,
		{
			props.onEventImpression,
			items,
			props.referralSource,
		}
	)

	local ref2 = React.useRef(nil)
	local scrollViewPositionChangedSignal, v = useCollectionImpressionsSignal()
	local dataUpdatedTimestamp, setDataUpdatedTimestamp = React.useState(os.clock())
	useEffect(function()
		setDataUpdatedTimestamp(os.clock())
	end, { props.virtualEvents })

	if #props.virtualEvents == 0 then
		return nil
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClipsDescendants = not props.peekViewFormat,
		LayoutOrder = props.layoutOrder,
	}, {
		EventsCarousel = React.createElement(CollectionCarousel, {
			scrollingFrameRef = ref2,
			title = localization.title,
			hideHeaderButton = true,
			items = items,
			renderItem = renderItem,
			getItemHeight = getItemHeight,
			onViewableItemsChanged = v,
			onChangeCanvasPosition = v,
			numColumns = if props.peekViewFormat then 1 else 2,
			columnGap = designTokens.Size.Size_300,
			fractionalItemAmount = 0.33,
			sideMargin = 0,
		}),
		FrameBoundsImpressionsTracker = React.createElement(FrameBoundsImpressionsTracker, {
			pageContext = props.referralSource,
			parentRef = ref2,
			impressionsTag = impressionsTag,
			scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
			sendImpressions = sendImpressions,
			dataUpdatedTimestamp = dataUpdatedTimestamp,
		}),
	})
end