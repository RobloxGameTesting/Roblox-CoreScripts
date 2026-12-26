local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useScreenSize = require(parent.CoreScriptsRoactCommon).useScreenSize
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local NotificationModalsManager = require(parent.NotificationModalsManager)
local GameTile = require(parent.GameTile)
local MouseIconOverrideService = require(parent.CoreScriptsCommon).MouseIconOverrideService

local useDesignTokens = require(parent.Style).useDesignTokens

local constants = require(Package.constants)
local logger = require(Package.logger)

local postRsvpStatus = require(Package.Common.postRsvpStatus)
local formatDateLocalized = require(Package.Common.formatDateLocalized)

local ServiceOverrideContext = require(Package.Components.CoreUI.ServiceOverrideContext)

local useContext = React.useContext

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local LoadableImage = UIBlox.App.Loading.LoadableImage
local useLocalization = Localization.Hooks.useLocalization

local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local getTextBoundsAsync = Foundation.Utility.getTextBoundsAsync
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local GameTileThumbnailBadges = GameTile.GameTileThumbnailBadges

local ScrollView = Foundation.ScrollView
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility

local rowalignytopgapmediumsizefull0 = game:DefineFastFlag("LuaAppFixRsvpPromptDescriptionScrolling", false)
local FFlagInGameRsvpPushUpsellEnabled = require(parent.SharedFlags).FFlagInGameRsvpPushUpsellEnabled

local function RsvpPrompt(props)
	local screenSize = useScreenSize()

	local v = props.enableInputDelayed == nil or props.enableInputDelayed

	local localization = useLocalization({
		joinEvent = "Feature.VirtualEvents.JoinEvent",
		notifyMe = "Feature.VirtualEvents.NotifyMe",
		unfollowEvent = "Feature.VirtualEvents.UnfollowEvent",
		notNowButton = "Feature.VirtualEvents.NotNowButton",
		dateAtTime = "Feature.VirtualEvents.Label.DateAtTime",
		toastText = "Feature.VirtualEvents.Label.ReminderSetForEventTime",
	})

	React.useEffect(function()
		MouseIconOverrideService.push("RSVPPromptOverride", Enum.OverrideMouseIconBehavior.ForceShow)

		return function()
			MouseIconOverrideService.pop("RSVPPromptOverride")
		end
	end, {})

	local eventDetails = props.promptData.eventDetails

	local displayTitle = eventDetails.displayTitle
	local displayDescription = eventDetails.displayDescription

	local thumbnails = eventDetails.thumbnails

	local id = constants.DEFAULT_EVENT_MEDIA_ID

	if thumbnails and thumbnails[1] and thumbnails[1].mediaId then
		id = thumbnails[1].mediaId
	end

	local roactService = useRoactService(RoactNetworking)

	local isGoing = eventDetails.userRsvpStatus == "going"

	local rsvpStatus = Enum.RsvpStatus.None
	if eventDetails.userRsvpStatus == "going" then
		rsvpStatus = Enum.RsvpStatus.Going
	elseif eventDetails.userRsvpStatus == "notGoing" then
		rsvpStatus = Enum.RsvpStatus.NotGoing
	end

	local text = localization.notifyMe
	if isGoing then
		text = localization.unfollowEvent
	end

	local dateTime
	local formattedDateLocalized
	if eventDetails.eventTime and eventDetails.eventTime.startUtc then
		dateTime = DateTime.fromIsoDate(eventDetails.eventTime.startUtc)
		if dateTime then
			formattedDateLocalized = formatDateLocalized(localization.dateAtTime, dateTime)
		end
	end

	local event = localization.joinEvent
	if isGoing then
		event = localization.unfollowEvent
	end

	local serviceOverride = useContext(ServiceOverrideContext)
	local socialService = serviceOverride.socialService

	local onActivated = React.useCallback(function()
		if isGoing then
			postRsvpStatus(roactService, props.promptData.eventId, "notGoing"):andThen(function()
				socialService:PromptRsvpToEventCompleted(
					props.promptData.eventId,
					true,
					Enum.RsvpStatus.NotGoing,
					rsvpStatus
				)
			end, function(err)
				socialService:PromptRsvpToEventCompleted(
					props.promptData.eventId,
					false,
					Enum.RsvpStatus.None,
					rsvpStatus
				)
				warn("Error updating rsvp status: ", err)
			end)
		else
			postRsvpStatus(roactService, props.promptData.eventId, "going"):andThen(function()
				socialService:PromptRsvpToEventCompleted(
					props.promptData.eventId,
					true,
					Enum.RsvpStatus.Going,
					rsvpStatus
				)

				local toastTitle = localization.toastText:gsub("{(.-)}", {
					eventName = displayTitle,
					eventTime = formattedDateLocalized,
				})

				NotificationModalsManager.SetUIBloxToast({
					toastTitle = toastTitle,
					sequenceNumber = DateTime.now().UnixTimestamp,
				})

				if FFlagInGameRsvpPushUpsellEnabled and props.onRsvpGoingSucceeded then
					xpcall(props.onRsvpGoingSucceeded, function(err)
						logger:warning("Error starting the push upsell: {}", tostring(err))
					end, props.promptData.eventId)
				end
			end, function(err)
				socialService:PromptRsvpToEventCompleted(
					props.promptData.eventId,
					false,
					Enum.RsvpStatus.None,
					rsvpStatus
				)
				warn("Error updating rsvp status: ", err)
			end)
		end
		props.closePrompt()
	end, { socialService, props.closePrompt, isGoing, props.onRsvpGoingSucceeded })

	local onCloseClicked = React.useCallback(function()
		local rsvpStatus2 = Enum.RsvpStatus.None
		if eventDetails.userRsvpStatus == "notGoing" then
			rsvpStatus2 = Enum.RsvpStatus.NotGoing
		elseif eventDetails.userRsvpStatus == "going" then
			rsvpStatus2 = Enum.RsvpStatus.Going
		end
		socialService:PromptRsvpToEventCompleted(props.promptData.eventId, true, rsvpStatus2, rsvpStatus)
		props.closePrompt()
	end, { socialService, props.closePrompt, eventDetails.userRsvpStatus })

	local buttonStackInfo = React.useMemo(function()
		return {
			buttons = {
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						delayInputSeconds = 2,
						enableInputDelayed = v,
						isDelayedInput = v,
						onActivated = onActivated,
						text = text,
					},
				},
			},
		}
	end, { localization, onActivated, v, text })

	local state, setState = React.useState(Vector2.new(0, 0))

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, { setState })

	local state2, setState2 = React.useState(0)
	local state3, setState3 = React.useState(0)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local callback = React.useCallback(function(p)
		local y = math.ceil(p.TextBounds.Y)
		if y > 0 then
			setState2(function(p)
				return if y ~= p then y else p
			end)
		end
	end, { setState2 })

	local designTokens = useDesignTokens()
	local size_300 = designTokens.Size.Size_300

	local tokens = useTokens()
	local bodyLarge = tokens.Typography.BodyLarge

	local overrideUseWideMode = props.overrideUseWideMode or screenSize.Y < 600 and screenSize.X > screenSize.Y

	React.useEffect(function()
		if rowalignytopgapmediumsizefull0 then
			setState2(0)
		end
	end, { overrideUseWideMode, displayDescription })

	React.useEffect(function()
		if rowalignytopgapmediumsizefull0 then
			if ref2.current then
				setState3(ref2.current.AbsoluteSize.Y)
			end
			return
		end
		local current = ref.current
		if not current then
			return
		end

		local flag = false
		task.spawn(function()
			local textBoundsAsync = getTextBoundsAsync(
				displayDescription,
				current.FontFace,
				current.TextSize,
				current.AbsoluteSize.X
			)

			if flag or not textBoundsAsync then
				return
			end

			setState2(textBoundsAsync.Y * current.LineHeight)

			if ref2.current then
				setState3(ref2.current.AbsoluteSize.Y)
			end
		end)

		return function()
			flag = true
		end
	end, { ref, state.X, displayDescription, overrideUseWideMode })

	local middleContent = React.useCallback(
		function()
			local v = screenSize.Y - 80 - 200
			if v < 80 then
				v = 80
			end

			if overrideUseWideMode then
				local v2 = state.X * 0.6
				if v > v2 * 1 / constants.THUMBNAIL_ASPECT_RATIO then
					v = v2 * 1 / constants.THUMBNAIL_ASPECT_RATIO
				end
				if rowalignytopgapmediumsizefull0 then
					v = math.max(v - state3 - size_300, 80)
				end
			end

			local state4 = if rowalignytopgapmediumsizefull0 and state2 == 0 then 80 else state2

			local yOffset = math.min(state4, v)

			local yOffset2 = v
			if not overrideUseWideMode then
				local v2 = v
				if rowalignytopgapmediumsizefull0 then
					v2 = math.max(v - state3 - size_300 * 2, 80)
				end

				if rowalignytopgapmediumsizefull0 then
					yOffset = math.min(state4, v2 * 0.4)
				else
					yOffset = math.min(state2, v2 * 0.4)
				end
				yOffset2 = v2 - yOffset
			end

			local udim = UDim2.new(1, 0, 0, yOffset2)
			if overrideUseWideMode then
				udim = UDim2.new(0.6, 0, 0, yOffset2)
			end

			local thumbnailFrame = React.createElement("Frame", {
				AutomaticSize = if overrideUseWideMode then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,
				Size = udim,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				Thumbnail = React.createElement(LoadableImage, {
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Image = "rbxassetid://" .. id,
					useShimmerAnimationWhileLoading = true,
					showFailedStateWhenLoadingFailed = true,
					cornerRadius = UDim.new(0, 8),
				}),

				AspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
					AspectRatio = constants.THUMBNAIL_ASPECT_RATIO,
					DominantAxis = Enum.DominantAxis.Width,
					AspectType = Enum.AspectType.FitWithinMaxSize,
				}),

				Overlay = if dateTime
					then React.createElement("Frame", {
						ZIndex = 2,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
					}, {
						Badge = React.createElement(GameTileThumbnailBadges, {
							tileBadgesByPosition = {
								ImageTopLeft = {
									{
										tileBadgeType = "Text",
										text = formattedDateLocalized,
									},
								},
							},
						}),
					})
					else nil,
			})

			local udim_2 = UDim2.new(1, 0, 0, yOffset)
			if overrideUseWideMode then
				if rowalignytopgapmediumsizefull0 then
					udim_2 = UDim2.new(0.4, -size_300, 0, yOffset)
				else
					udim_2 = UDim2.new(0.4, 0, 0, yOffset)
				end
			end

			local bodyScrollView

			if rowalignytopgapmediumsizefull0 then
				local state5 = if state2 > 0 then state2 else 10000
				bodyScrollView = React.createElement("ScrollingFrame", {
					LayoutOrder = 3,
					Size = udim_2,
					CanvasSize = UDim2.new(0, 0, 0, state5 + 2),
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ScrollBarThickness = 0,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ClipsDescendants = true,
				}, {
					Body = React.createElement("TextLabel", {
						Size = UDim2.new(1, 0, 0, state5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Text = displayDescription,
						TextTruncate = Enum.TextTruncate.None,
						TextWrapped = true,
						FontFace = normalizeFontFace(bodyLarge.Font),
						TextSize = bodyLarge.FontSize,
						LineHeight = bodyLarge.LineHeight,
						TextColor3 = tokens.Color.Content.Emphasis.Color3,
						TextTransparency = tokens.Color.Content.Emphasis.Transparency,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						[React.Change.TextBounds] = callback,
						ref = ref,
					}),
				})
			else
				bodyScrollView = React.createElement(ScrollView, {
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.fromScale(1, 0),
						scrollBarVisibility = ScrollBarVisibility.Auto,
						ScrollingDirection = Enum.ScrollingDirection.Y,
						VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
					},
					tag = "col align-y-top",
					LayoutOrder = 3,
					Size = udim_2,
				}, {
					Body = React.createElement(Text, {
						tag = "size-full-0 text-body-large text-align-y-top text-align-x-left",
						Text = displayDescription,
						TextWrapped = true,
						Size = UDim2.new(1, 0, 0, state2),
						padding = Vector2.new(0, 0),
						ref = ref,
					}),
				})
			end

			if overrideUseWideMode then
				return React.createElement(View, {
					Size = UDim2.new(1, 0, 0, 0),
					tag = "col align-x-center size-full-0 auto-y gap-medium",
					onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				}, {
					Title = React.createElement(Text, {
						tag = "size-full-0 auto-y text-title-large text-align-x-left",
						Text = displayTitle,
						LayoutOrder = 1,
						ref = ref2,
					}),

					Contents = React.createElement(View, {
						LayoutOrder = 2,
						tag = {
							["row align-y-top gap-medium size-full-0"] = rowalignytopgapmediumsizefull0,
							["row align-y-center gap-medium size-full-0"] = not rowalignytopgapmediumsizefull0,
						},
						Size = UDim2.new(1, 0, 0, yOffset2),
					}, {
						ThumbnailFrame = thumbnailFrame,
						BodyScrollView = bodyScrollView,
					}),
				})
			end
			return React.createElement(View, {
				Size = UDim2.new(1, 0, 0, 0),
				tag = "col align-x-center size-full-0 auto-y gap-medium",
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			}, {
				ThumbnailFrame = thumbnailFrame,
				Title = React.createElement(Text, {
					tag = "size-full-0 auto-y text-title-large text-align-x-left",
					Text = displayTitle,
					LayoutOrder = 2,
					ref = ref2,
				}),

				BodyScrollView = bodyScrollView,
			})
		end,
		{
			id,
			displayTitle,
			displayDescription,
			dateTime,
			formattedDateLocalized,
			state,
			state2,
			onAbsoluteSizeChanged,
			screenSize,
			size_300,
			state3,
			tokens,
			bodyLarge,
			callback,
			overrideUseWideMode,
			props.overrideUseWideMode,
		}
	)

	return React.createElement(InteractiveAlert, {
		onCloseClicked = onCloseClicked,
		buttonStackInfo = buttonStackInfo,
		isMiddleContentFocusable = false,
		middleContent = middleContent,
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = screenSize,
		title = event,
	})
end

return RsvpPrompt