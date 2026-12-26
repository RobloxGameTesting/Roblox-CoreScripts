local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local parent = VirtualEvents.Parent
local React = require(parent.React)
local GameTile = require(parent.GameTile)
local GraphQLServer = require(parent.GraphQLServer)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useLocalization = require(parent.Localization).Hooks.useLocalization
local GamePlayButton = require(parent.GamePlayButton)
local NotificationModalsManager = require(parent.NotificationModalsManager)
local Style = require(parent.Style)
local UIBlox = require(parent.UIBlox)
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local useDesignTokens = Style.useDesignTokens
local HoldDetector = require(parent.HoldToPlay).HoldDetector
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local GameTileView = GameTile.GameTileView
local GridTileTextFooter = GameTile.GridTileTextFooter
local GameTileThumbnailBadges = GameTile.GameTileThumbnailBadges
local FooterCornerButtonStyle = GameTile.FooterCornerButtonStyle

local usePlayButtonState = GamePlayButton.usePlayButtonState
local PlayButtonStates = GamePlayButton.PlayButtonStates

local formatDateLocalized = require(VirtualEvents.Common.formatDateLocalized)
local getVirtualEventDates = require(VirtualEvents.Common.getVirtualEventDates)
local fetchEventThumbnail = require(VirtualEvents.Common.fetchEventThumbnail)
local getEventCtaButtonState = require(VirtualEvents.Common.getEventCtaButtonState)
local EventWideFooterButton = require(VirtualEvents.Components.EventsListCarousel.EventWideFooterButton)

local useEffect = React.useEffect
local useState = React.useState
local useMemo = React.useMemo
local useCallback = React.useCallback

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagLuaAppSduiEventDetailsEnabled = require(parent.SharedFlags).FFlagLuaAppSduiEventDetailsEnabled

local function fn() end

return function(props)
	local designTokens = useDesignTokens()
	local textSizeOffset = useTextSizeOffset()
	local event = props.Event
	local virtualEventDates = getVirtualEventDates(event)

	local flag = DateTime.now().UnixTimestamp >= virtualEventDates.startDate.UnixTimestamp
	local isGoing = event.userRsvpStatus == "going"
	local buttonStyle = useMemo(function()
		if flag then
			return FooterCornerButtonStyle.Play
		elseif isGoing then
			return FooterCornerButtonStyle.Following
		end
		return FooterCornerButtonStyle.Follow
	end, { flag, isGoing })

	local roactService = useRoactService(RoactNetworking)
	local playButtonState = usePlayButtonState(roactService, props.Event.universeId or "")
	local isPlayable = playButtonState.playButtonState == PlayButtonStates.Playable
		or GetFFlagIsSquadEnabled() and playButtonState.playButtonState == PlayButtonStates.PlayableWithParty

	local localization = useLocalization({
		HappeningNow = "Feature.Home.Label.HappeningNow",
		DateAtTime = "Feature.VirtualEvents.Label.DateAtTime",
		ToastText = "Feature.VirtualEvents.Label.ReminderSetForEventTime",
	})

	local callback = useCallback(function()
		if not isPlayable then
			return
		end
		if flag then
			props.onJoinEvent(event)
		else
			local text = event.userRsvpStatus ~= "going" and "going" or "notGoing"

			if props.onRsvpChanged then
				props.onRsvpChanged(event, text)
			end
		end
	end, { flag, props.onJoinEvent, props.onRsvpChanged, event.userRsvpStatus, event, isPlayable })

	local ref = React.useRef(event.userRsvpStatus)
	useEffect(
		function()
			if
				(
					not FFlagLuaAppSduiEventDetailsEnabled
					or not props.suppressRsvpReminderToastBecauseEventDetailsFocused
				)
				and ref.current
				and ref.current ~= "going"
				and event.userRsvpStatus == "going"
			then
				local eventTime = formatDateLocalized(localization.DateAtTime, virtualEventDates.startDate)
				local toastTitle = localization.ToastText:gsub("{(.-)}", {
					eventName = event.displayTitle,
					eventTime = eventTime,
				})

				NotificationModalsManager.SetUIBloxToast({
					toastTitle = toastTitle,
					sequenceNumber = DateTime.now().UnixTimestamp,
				})
			end
			ref.current = event.userRsvpStatus
		end,
		{
			event.userRsvpStatus,
			event.displayTitle,
			virtualEventDates.startDate,
			localization.DateAtTime,
			localization.ToastText,
			if FFlagLuaAppSduiEventDetailsEnabled then props.suppressRsvpReminderToastBecauseEventDetailsFocused else nil,
		}
	)

	local image, setImage = useState(nil)

	useEffect(function()
		local flag = true
		fetchEventThumbnail(roactService, event.id, props.DefaultThumbnail):andThen(function(p)
			if flag then
				setImage(p)
			end
		end)
		return function()
			flag = false
		end
	end, { event.id, props.DefaultThumbnail })

	local ref2 = React.useRef(nil)
	React.useEffect(function()
		ImpressionsTagUtility.AddTag(ref2, props.impressionsTag, props.layoutOrder)
		return function()
			ImpressionsTagUtility.RemoveTag(ref2, props.impressionsTag, props.layoutOrder)
		end
	end, { ref2, props.impressionsTag, props.layoutOrder })

	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(false)
	local focusNavigationEventName

	local setDisabledForHold = React.useCallback(function(current: boolean)
		ref4.current = current
	end, {})

	local eventCtaButtonState = getEventCtaButtonState(playButtonState)
	local isJoinEventDisabled = eventCtaButtonState.isJoinEventDisabled
	local isRsvpDisabled = eventCtaButtonState.isRsvpDisabled

	local disabled

	if buttonStyle == FooterCornerButtonStyle.Follow then
		focusNavigationEventName = FocusNavigationEventNameEnum.HoldToNotifyMe
		disabled = isRsvpDisabled
	elseif buttonStyle == FooterCornerButtonStyle.Following then
		focusNavigationEventName = FocusNavigationEventNameEnum.HoldToUnfollowEvent
		disabled = isRsvpDisabled
	else
		focusNavigationEventName = FocusNavigationEventNameEnum.HoldToJoinEvent
		disabled = isJoinEventDisabled
	end

	local v = if disabled then fn else callback

	local onActivated = useCallback(function()
		if ref4.current then
			return
		end
		props.onTileActivated(props.Event)
	end, { props.onTileActivated, props.Event })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = props.size,
		ref = ref2,
	}, {
		GameTile = React.createElement(GameTileView, {
			forwardRef = ref3,
			imageAspectRatio = 16 / 9,
			image = image,
			backgroundStyle = props.backgroundStyle,
			isContained = true,
			Size = UDim2.fromScale(1, 1),
			title = event.displayTitle or "",
			onActivated = onActivated,
			footerMetadata = React.createElement(GridTileTextFooter, {
				text = event.displaySubtitle or event.displayDescription or "",
				useLargerFont = true,
			}),
			thumbnailOverlay = React.createElement(GameTileThumbnailBadges, {
				tileBadgesByPosition = {
					ImageTopLeft = {
						{
							tileBadgeType = "Text",
							text = if flag
								then localization.HappeningNow
								else formatDateLocalized(localization.DateAtTime, virtualEventDates.startDate),
						},
					},
				},
			}),
			hidePlayButton = true,
			isHovered = false,
			extraFooterSpace =
				if not props.disableButtons then designTokens.Size.Size_700 + designTokens.Size.Size_200 else nil,

			extraFooterContent = if not props.disableButtons
				then React.createElement(EventWideFooterButton, {
					buttonStyle = buttonStyle,
					disabled = disabled,
					onActivated = v,
					key = "WideFooterButton",
				})
				else nil,

			textSizeOffset = textSizeOffset,
		}),
		HoldDetector = if ref3 and ref3.current
			then React.createElement(HoldDetector, {
				guiObject = ref3.current,
				onHoldDetected = v,
				setDisabledForHold = setDisabledForHold,
				keyCode = Enum.KeyCode.ButtonA,
				focusNavigationEventName = focusNavigationEventName,
			})
			else nil,
	})
end